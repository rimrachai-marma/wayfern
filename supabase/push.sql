-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It remembers each phone that should get alerts, and keeps the list on the
-- Notifications screen. Run messages.sql, community.sql and offers.sql first.
-- It is safe to run again.
-- Also see docs/push-notifications.md for the rest of the setup.

create table if not exists public.device_tokens (
  -- Firebase's address for one phone. A phone belongs to one account at a time.
  token      text primary key,
  user_id    uuid not null references auth.users (id) on delete cascade,
  platform   text not null default 'android',
  updated_at timestamptz not null default now()
);

alter table public.device_tokens enable row level security;

-- The app can only remove a phone from the signed-in account (when signing
-- out). Nobody can read these from the app: only the push-message function,
-- which uses the service role, looks them up.
grant delete on public.device_tokens to authenticated;

drop policy if exists "Remove own devices" on public.device_tokens;
create policy "Remove own devices" on public.device_tokens
  for delete to authenticated
  using ((select auth.uid()) = user_id);

-- Saves a phone for the signed-in account. A function is used instead of a
-- plain insert because a phone that was last used by someone else must move to
-- the new account, which the table's own rules would not allow.
create or replace function public.register_device(
  device_token text,
  device_platform text default 'android'
) returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'Not signed in';
  end if;
  insert into public.device_tokens (token, user_id, platform, updated_at)
  values (device_token, auth.uid(), device_platform, now())
  on conflict (token) do update
    set user_id = excluded.user_id,
        platform = excluded.platform,
        updated_at = now();
end;
$$;

revoke all on function public.register_device(text, text) from public, anon;
grant execute on function public.register_device(text, text) to authenticated;

-- In-app notifications ---------------------------------------------------------
-- The list on the Notifications screen. Rows are added by the database itself
-- when something happens for a person: a private message, a comment or reply on
-- their post, or a new offer. The app never adds one, so nobody can put a
-- notification in front of someone else by hand.

create table if not exists public.notifications (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null references auth.users (id) on delete cascade,
  kind       text not null check (kind in ('message', 'comment', 'offer')),
  title      text not null,
  body       text not null default '',
  -- What opens when it is tapped: partner_id and partner_name for a message,
  -- post_id for a comment.
  data       jsonb not null default '{}'::jsonb,
  is_read    boolean not null default false,
  created_at timestamptz not null default now()
);

-- A person's list, newest first.
create index if not exists notifications_user_idx
  on public.notifications (user_id, created_at desc, id desc);

alter table public.notifications enable row level security;

-- You can read your own, mark them read and remove them. Nothing else.
grant select, delete on public.notifications to authenticated;
grant update (is_read) on public.notifications to authenticated;

drop policy if exists "Read own notifications" on public.notifications;
create policy "Read own notifications" on public.notifications
  for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Mark own notifications read" on public.notifications;
create policy "Mark own notifications read" on public.notifications
  for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "Remove own notifications" on public.notifications;
create policy "Remove own notifications" on public.notifications
  for delete to authenticated
  using ((select auth.uid()) = user_id);

-- A private message: tells the person it was sent to. Messages from the same
-- person pile into one unread notification instead of one for every line.
create or replace function public.notify_new_message()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  preview text := coalesce(nullif(new.body, ''), 'Sent you a photo');
begin
  update public.notifications
     set body = preview, created_at = now()
   where user_id = new.recipient_id
     and kind = 'message'
     and not is_read
     and data ->> 'partner_id' = new.sender_id::text;
  if not found then
    insert into public.notifications (user_id, kind, title, body, data)
    values (
      new.recipient_id, 'message', new.sender_name, preview,
      jsonb_build_object(
        'partner_id', new.sender_id, 'partner_name', new.sender_name));
  end if;
  return null;
end;
$$;

drop trigger if exists direct_messages_notify on public.direct_messages;
create trigger direct_messages_notify
  after insert on public.direct_messages
  for each row execute function public.notify_new_message();

-- A comment tells the author of the post. A reply tells the author of the
-- comment it answers instead. Answering yourself tells nobody.
create or replace function public.notify_new_comment()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  owner uuid;
  parent_owner uuid;
  heading text := new.author || ' commented on your post';
begin
  select p.user_id into owner from public.posts p where p.id = new.post_id;
  if new.parent_id is not null then
    select c.user_id into parent_owner
      from public.post_comments c where c.id = new.parent_id;
    if parent_owner is not null then
      owner := parent_owner;
      heading := new.author || ' replied to your comment';
    end if;
  end if;
  if owner is null or owner = new.user_id then
    return null;
  end if;
  insert into public.notifications (user_id, kind, title, body, data)
  values (
    owner, 'comment', heading, new.body,
    jsonb_build_object('post_id', new.post_id));
  return null;
end;
$$;

drop trigger if exists post_comments_notify on public.post_comments;
create trigger post_comments_notify
  after insert on public.post_comments
  for each row execute function public.notify_new_comment();

-- An offer that starts running (added switched on, or switched on later)
-- tells everyone. This writes a row for every account, which is fine for a
-- small app; a big one would show offers to everyone from the offers table
-- instead.
create or replace function public.notify_new_offer()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  place text;
begin
  if not new.is_active
     or (new.ends_on is not null and new.ends_on < current_date)
     or (tg_op = 'UPDATE' and old.is_active) then
    return null;
  end if;
  if new.scope = 'country' then
    select c.name into place from public.countries c where c.id = new.country_id;
  elsif new.scope = 'destination' then
    select d.name into place from public.destinations d
     where d.id = new.destination_id;
  end if;
  insert into public.notifications (user_id, kind, title, body)
  select u.id, 'offer', new.name,
         new.percent || '% off '
           || case when place is null then 'everywhere' else 'in ' || place end
    from auth.users u;
  return null;
end;
$$;

drop trigger if exists offers_notify on public.offers;
create trigger offers_notify
  after insert or update of is_active on public.offers
  for each row execute function public.notify_new_offer();

-- Realtime: a new notification reaches an open app straight away. Realtime
-- follows the read policy above, so nobody is sent one that is not theirs.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public' and tablename = 'notifications'
  ) then
    alter publication supabase_realtime add table public.notifications;
  end if;
end;
$$;
