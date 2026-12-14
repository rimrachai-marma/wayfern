-- Run this in the Supabase dashboard: SQL Editor > New query.
-- Run it after messages.sql.
-- It adds "delivered" and "Seen" to private messages, and lets signed-in users
-- use the live connections for online status and the typing indicator.
--
-- It is safe to run again.

-- Empty until the other person's app has received the message.
alter table public.direct_messages
  add column if not exists delivered_at timestamptz;

-- Nobody may edit messages, so marking them delivered goes through this
-- function. It can only touch messages sent to the person calling it, and only
-- this one column.
create or replace function public.mark_messages_delivered()
returns void
language sql
security definer
set search_path = ''
as $$
  update public.direct_messages
  set delivered_at = now()
  where recipient_id = (select auth.uid()) and delivered_at is null;
$$;

revoke all on function public.mark_messages_delivered() from public, anon;
grant execute on function public.mark_messages_delivered() to authenticated;

-- Empty until the other person opens the conversation.
alter table public.direct_messages
  add column if not exists read_at timestamptz;

-- Like mark_messages_delivered: it can only touch messages sent to the person
-- calling it, here just those from one sender.
create or replace function public.mark_messages_seen(partner uuid)
returns void
language sql
security definer
set search_path = ''
as $$
  update public.direct_messages
  set read_at = now(), delivered_at = coalesce(delivered_at, now())
  where recipient_id = (select auth.uid())
    and sender_id = partner
    and read_at is null;
$$;

revoke all on function public.mark_messages_seen(uuid) from public, anon;
grant execute on function public.mark_messages_seen(uuid) to authenticated;

-- Online status and typing use private Realtime channels, which are closed to
-- everyone until a policy allows them. Signed-in users may use the "online"
-- channel and chat rooms; a private conversation only admits its two people,
-- whose ids are in its name.
drop policy if exists "Wayfern live receive" on realtime.messages;
create policy "Wayfern live receive" on realtime.messages
  for select to authenticated
  using (
    realtime.topic() = 'online'
    or realtime.topic() like 'room:%'
    or (
      realtime.topic() like 'dm:%'
      and (select auth.uid())::text
          = any (string_to_array(realtime.topic(), ':'))
    )
  );

drop policy if exists "Wayfern live send" on realtime.messages;
create policy "Wayfern live send" on realtime.messages
  for insert to authenticated
  with check (
    realtime.topic() = 'online'
    or realtime.topic() like 'room:%'
    or (
      realtime.topic() like 'dm:%'
      and (select auth.uid())::text
          = any (string_to_array(realtime.topic(), ':'))
    )
  );
