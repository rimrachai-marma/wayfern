-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It creates private one-to-one messages. Only the two people in a
-- conversation can read it, even though everyone shares the same table.

create table if not exists public.direct_messages (
  id             uuid primary key default gen_random_uuid(),
  sender_id      uuid not null default auth.uid()
                 references auth.users (id) on delete cascade,
  recipient_id   uuid not null
                 references auth.users (id) on delete cascade,
  -- Names are copied onto each message, so the inbox needs no extra lookup.
  sender_name    text not null check (char_length(sender_name) between 1 and 80),
  recipient_name text not null check (char_length(recipient_name) between 1 and 80),
  body           text not null check (char_length(body) between 1 and 500),
  created_at     timestamptz not null default now(),
  check (sender_id <> recipient_id)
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

-- You can only send as yourself.
drop policy if exists "Send as yourself" on public.direct_messages;
create policy "Send as yourself" on public.direct_messages
  for insert to authenticated
  with check ((select auth.uid()) = sender_id);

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
