-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It creates a live chat room for each destination.

create table if not exists public.messages (
  id             uuid primary key default gen_random_uuid(),
  destination_id text not null,
  user_id        uuid not null default auth.uid()
                 references auth.users (id) on delete cascade,
  author         text not null check (char_length(author) between 1 and 80),
  body           text not null check (char_length(body) between 1 and 500),
  -- A deleted message is only marked, so open chats hear about it right away.
  deleted        boolean not null default false,
  created_at     timestamptz not null default now()
);

create index if not exists messages_by_room
  on public.messages (destination_id, created_at);

alter table public.messages enable row level security;

grant select, insert, update on public.messages to authenticated;

-- Only logged-in users can read the chat.
drop policy if exists "Read messages" on public.messages;
create policy "Read messages" on public.messages for select to authenticated
  using (true);

drop policy if exists "Send own messages" on public.messages;
create policy "Send own messages" on public.messages for insert
  to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "Change own messages" on public.messages;
create policy "Change own messages" on public.messages for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Realtime: tell connected apps about changes to this table.
do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public' and tablename = 'messages'
  ) then
    alter publication supabase_realtime add table public.messages;
  end if;
end $$;
