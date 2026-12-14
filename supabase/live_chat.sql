-- Run this in the Supabase dashboard: SQL Editor > New query.
-- Run it after messages.sql and message_photos.sql.
-- It adds "delivered" ticks to private messages, and lets signed-in users use
-- the live connections for online status and the typing indicator.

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
