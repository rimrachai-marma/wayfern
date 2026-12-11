-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It creates the community feed: posts, likes, comments and a place for photos.

-- Tables ----------------------------------------------------------------------

create table if not exists public.posts (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid()
             references auth.users (id) on delete cascade,
  author     text not null check (char_length(author) between 1 and 80),
  body       text not null check (char_length(body) between 1 and 500),
  -- Where the photo is in storage, if the post has one.
  image_path text,
  created_at timestamptz not null default now()
);

create table if not exists public.post_likes (
  -- Deleting a post deletes its likes and comments too ("cascade").
  post_id uuid not null references public.posts (id) on delete cascade,
  user_id uuid not null default auth.uid()
          references auth.users (id) on delete cascade,
  -- One like per person per post.
  primary key (post_id, user_id)
);

create table if not exists public.post_comments (
  id         uuid primary key default gen_random_uuid(),
  post_id    uuid not null references public.posts (id) on delete cascade,
  user_id    uuid not null default auth.uid()
             references auth.users (id) on delete cascade,
  author     text not null check (char_length(author) between 1 and 80),
  body       text not null check (char_length(body) between 1 and 300),
  created_at timestamptz not null default now()
);

-- Who may do what: everyone reads, people change only their own ----------------

alter table public.posts enable row level security;
alter table public.post_likes enable row level security;
alter table public.post_comments enable row level security;

grant select on public.posts, public.post_likes, public.post_comments
  to anon, authenticated;
grant insert, delete on public.posts, public.post_likes, public.post_comments
  to authenticated;

drop policy if exists "Posts are public" on public.posts;
create policy "Posts are public" on public.posts for select using (true);

drop policy if exists "Add own posts" on public.posts;
create policy "Add own posts" on public.posts for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Delete own posts" on public.posts;
create policy "Delete own posts" on public.posts for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Likes are public" on public.post_likes;
create policy "Likes are public" on public.post_likes for select using (true);

drop policy if exists "Add own likes" on public.post_likes;
create policy "Add own likes" on public.post_likes for insert to authenticated
  with check ((select auth.uid()) = user_id);

drop policy if exists "Delete own likes" on public.post_likes;
create policy "Delete own likes" on public.post_likes for delete to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "Comments are public" on public.post_comments;
create policy "Comments are public" on public.post_comments for select
  using (true);

drop policy if exists "Add own comments" on public.post_comments;
create policy "Add own comments" on public.post_comments for insert
  to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "Delete own comments" on public.post_comments;
create policy "Delete own comments" on public.post_comments for delete
  to authenticated using ((select auth.uid()) = user_id);

-- Photo storage ----------------------------------------------------------------

-- A public bucket: anyone with a photo's address can see it. Images up to 5 MB.
insert into storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
values
  ('post-photos', 'post-photos', true, 5242880,
   array['image/jpeg', 'image/png', 'image/webp'])
on conflict (id) do nothing;

-- Each user uploads into a folder named after their id, and can only touch that.
drop policy if exists "Upload own photos" on storage.objects;
create policy "Upload own photos" on storage.objects for insert to authenticated
  with check (
    bucket_id = 'post-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "See own photo files" on storage.objects;
create policy "See own photo files" on storage.objects for select
  to authenticated using (
    bucket_id = 'post-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

drop policy if exists "Delete own photos" on storage.objects;
create policy "Delete own photos" on storage.objects for delete to authenticated
  using (
    bucket_id = 'post-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
