-- Run this in the Supabase dashboard: SQL Editor > New query.
--
-- Two additions to the community feed (run community.sql first):
--
--   1. Several photos on one post (up to 6), shown as a swipeable slider.
--      They move to their own table, post_images. The one photo a post could
--      have before is copied over, then posts.image_path is removed.
--   2. Replies to comments, nested like a thread: a reply points at the comment
--      it answers (post_comments.parent_id). Deleting a comment also deletes the
--      replies under it.
--
-- It is safe to run again.

-- 1. Photos --------------------------------------------------------------------

create table if not exists public.post_images (
  id         bigint generated always as identity primary key,
  -- Deleting a post deletes its photo rows (the app removes the files).
  post_id    uuid not null references public.posts (id) on delete cascade,
  -- Where the photo is in the post-photos storage bucket.
  path       text not null,
  -- 0 first. The first photo is the one shown first in the slider.
  sort_order integer not null default 0,
  unique (post_id, path)
);

create index if not exists post_images_post_idx
  on public.post_images (post_id, sort_order);

-- Copy the single photo each post had, then drop the old column.
do $$
begin
  if exists (
    select 1 from information_schema.columns
    where table_schema = 'public' and table_name = 'posts'
      and column_name = 'image_path'
  ) then
    execute $q$
      insert into public.post_images (post_id, path, sort_order)
      select id, image_path, 0
      from public.posts
      where image_path is not null
      on conflict (post_id, path) do nothing
    $q$;
    alter table public.posts drop column image_path;
  end if;
end $$;

-- At most 6 photos on one post.
create or replace function public.limit_post_images()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if (select count(*) from public.post_images where post_id = new.post_id) >= 6 then
    raise exception 'A post can have at most 6 photos';
  end if;
  return new;
end;
$$;

drop trigger if exists post_images_limit on public.post_images;
create trigger post_images_limit
  before insert on public.post_images
  for each row execute function public.limit_post_images();

alter table public.post_images enable row level security;

grant select on public.post_images to anon, authenticated;
grant insert, delete on public.post_images to authenticated;

drop policy if exists "Post photos are public" on public.post_images;
create policy "Post photos are public"
  on public.post_images for select using (true);

-- Only the author of a post can add or remove its photos.
drop policy if exists "Add photos to own posts" on public.post_images;
create policy "Add photos to own posts" on public.post_images
  for insert to authenticated
  with check (exists (
    select 1 from public.posts p
    where p.id = post_id and p.user_id = (select auth.uid())
  ));

drop policy if exists "Remove photos from own posts" on public.post_images;
create policy "Remove photos from own posts" on public.post_images
  for delete to authenticated
  using (exists (
    select 1 from public.posts p
    where p.id = post_id and p.user_id = (select auth.uid())
  ));

-- 2. Replies -------------------------------------------------------------------

alter table public.post_comments
  add column if not exists parent_id uuid
  references public.post_comments (id) on delete cascade;

create index if not exists post_comments_parent_idx
  on public.post_comments (parent_id);

-- A reply must be on the same post as the comment it answers.
create or replace function public.check_comment_parent()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.parent_id is not null and not exists (
    select 1 from public.post_comments c
    where c.id = new.parent_id and c.post_id = new.post_id
  ) then
    raise exception 'A reply must answer a comment on the same post';
  end if;
  return new;
end;
$$;

drop trigger if exists post_comments_check_parent on public.post_comments;
create trigger post_comments_check_parent
  before insert on public.post_comments
  for each row execute function public.check_comment_parent();
