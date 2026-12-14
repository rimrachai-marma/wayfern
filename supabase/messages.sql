-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It creates private one-to-one messages. Only the two people in a
-- conversation can read it, even though everyone shares the same table.
-- A message can carry a photo. Photos live in a PRIVATE bucket: only the person
-- who sent a photo and the person it was sent to can open it.
--
-- It is safe to run again.

create table if not exists public.direct_messages (
  id             uuid primary key default gen_random_uuid(),
  sender_id      uuid not null default auth.uid()
                 references auth.users (id) on delete cascade,
  recipient_id   uuid not null
                 references auth.users (id) on delete cascade,
  -- Names are copied onto each message, so the inbox needs no extra lookup.
  sender_name    text not null check (char_length(sender_name) between 1 and 80),
  recipient_name text not null check (char_length(recipient_name) between 1 and 80),
  body           text not null,
  -- Where the photo is in storage, if the message has one.
  image_path     text,
  created_at     timestamptz not null default now(),
  check (sender_id <> recipient_id)
);

-- For a table made before messages could carry photos.
alter table public.direct_messages add column if not exists image_path text;

-- A message needs text, a photo, or both.
alter table public.direct_messages
  drop constraint if exists direct_messages_body_check;
alter table public.direct_messages
  drop constraint if exists direct_messages_body_or_photo;
alter table public.direct_messages
  add constraint direct_messages_body_or_photo check (
    char_length(body) <= 500
    and (char_length(body) >= 1 or image_path is not null)
  );

create index if not exists direct_messages_by_sender
  on public.direct_messages (sender_id, created_at);
create index if not exists direct_messages_by_recipient
  on public.direct_messages (recipient_id, created_at);

alter table public.direct_messages enable row level security;

grant select, insert on public.direct_messages to authenticated;

-- You can read a message only if you sent it or it was sent to you.
drop policy if exists "Read own conversations" on public.direct_messages;
create policy "Read own conversations" on public.direct_messages
  for select to authenticated
  using ((select auth.uid()) in (sender_id, recipient_id));

-- You can only send as yourself, and only attach a photo from your own folder.
-- (Without the folder rule, someone could point a message at another person's
-- photo and so gain the right to open it.)
drop policy if exists "Send as yourself" on public.direct_messages;
create policy "Send as yourself" on public.direct_messages
  for insert to authenticated
  with check (
    (select auth.uid()) = sender_id
    and (
      image_path is null
      or (storage.foldername(image_path))[1] = (select auth.uid())::text
    )
  );

-- Realtime: new messages reach an open app straight away. Realtime follows the
-- read policy above, so nobody is sent a message that is not theirs.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public' and tablename = 'direct_messages'
  ) then
    alter publication supabase_realtime add table public.direct_messages;
  end if;
end $$;

-- Photo storage ----------------------------------------------------------------

-- A private bucket: a photo can only be opened through a short-lived link that
-- the app asks for, and only if the policies below allow it. Up to 5 MB.
insert into storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
values
  ('message-photos', 'message-photos', false, 5242880,
   array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- Each user uploads into a folder named after their id.
drop policy if exists "Upload own message photos" on storage.objects;
create policy "Upload own message photos" on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'message-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- You can open a photo if it is in your folder (you sent it) or it was sent to
-- you in a message.
drop policy if exists "See message photos of my conversations" on storage.objects;
create policy "See message photos of my conversations" on storage.objects
  for select to authenticated
  using (
    bucket_id = 'message-photos'
    and (
      (storage.foldername(name))[1] = (select auth.uid())::text
      or exists (
        select 1 from public.direct_messages m
        where m.image_path = storage.objects.name
          and m.recipient_id = (select auth.uid())
      )
    )
  );

-- Only the sender can delete their photo (the app does this if a send fails).
drop policy if exists "Delete own message photos" on storage.objects;
create policy "Delete own message photos" on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'message-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
