-- Run this in the Supabase dashboard: SQL Editor > New query.
-- Run it after live_chat.sql. It adds "Seen" to private messages.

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
