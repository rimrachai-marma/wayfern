-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It remembers each phone that should get alerts. Run messages.sql first.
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
