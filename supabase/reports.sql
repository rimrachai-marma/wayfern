-- Run this in the Supabase dashboard: SQL Editor > New query.
-- Run community.sql first. This lets people report community posts.
--
-- Reviewing reports: Table Editor > post_reports shows who reported which post
-- and why. To remove a bad post, delete its row in the posts table; its likes,
-- comments and reports go with it.

create table if not exists public.post_reports (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.posts (id) on delete cascade,
  user_id    uuid not null default auth.uid()
             references auth.users (id) on delete cascade,
  reason     text not null check (reason in ('spam', 'inappropriate', 'other')),
  created_at timestamptz not null default now(),
  -- One report per person per post.
  unique (post_id, user_id)
);

alter table public.post_reports enable row level security;

grant select, insert on public.post_reports to authenticated;

-- Anyone logged in can report. Nobody can read other people's reports, so a
-- reporter cannot be found; you read them here in the dashboard.
drop policy if exists "Report posts" on public.post_reports;
create policy "Report posts" on public.post_reports for insert
  to authenticated with check ((select auth.uid()) = user_id);

-- Each person can see their own reports, so the app can hide those posts.
drop policy if exists "See own reports" on public.post_reports;
create policy "See own reports" on public.post_reports for select
  to authenticated using ((select auth.uid()) = user_id);
