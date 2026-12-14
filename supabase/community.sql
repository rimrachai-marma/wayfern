-- Run this in the Supabase dashboard: SQL Editor > New query.
-- It creates the community feed: posts with up to 6 photos each, likes, and
-- comments with nested replies.
--
-- It is safe to run again.

-- Tables ----------------------------------------------------------------------

create table if not exists public.posts (
  id         uuid primary key default gen_random_uuid(),
  user_id    uuid not null default auth.uid()
             references auth.users (id) on delete cascade,
  author     text not null check (char_length(author) between 1 and 80),
  body       text not null check (char_length(body) between 1 and 500),
  created_at timestamptz not null default now()
);

-- The feed is read a page at a time, newest first. This keeps that quick when
-- there are many posts.
create index if not exists posts_feed_idx
  on public.posts (created_at desc, id desc);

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

-- Editing: only the text of your own post. The database notes when it changed.
alter table public.posts add column if not exists edited_at timestamptz;

revoke update on public.posts from anon, authenticated;
grant update (body) on public.posts to authenticated;

drop policy if exists "Edit own posts" on public.posts;
create policy "Edit own posts" on public.posts for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create or replace function public.mark_post_edited()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.body is distinct from old.body then
    new.edited_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists posts_mark_edited on public.posts;
create trigger posts_mark_edited
  before update on public.posts
  for each row execute function public.mark_post_edited();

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

-- Photos on a post --------------------------------------------------------------------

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

-- A post used to hold one photo itself. For a table made back then, copy it
-- over and drop the old column.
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

-- Changes a post's text and photos in one step, so it is never left half
-- edited. photo_paths is every photo the post should have, in order: ones it
-- already has, or new uploads from the author's own folder.
create or replace function public.edit_post(
  edited_post uuid,
  new_body text,
  photo_paths text[]
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  old_paths text[];
begin
  -- Locks the post, so two edits cannot mix.
  perform 1 from public.posts
  where id = edited_post and user_id = (select auth.uid())
  for update;
  if not found then
    raise exception 'The post was not changed';
  end if;

  select coalesce(array_agg(path order by sort_order), '{}') into old_paths
  from public.post_images where post_id = edited_post;

  if exists (
    select 1 from unnest(photo_paths) as new_path
    where new_path <> all (old_paths)
      and new_path not like (select auth.uid())::text || '/%'
  ) then
    raise exception 'Not your photo';
  end if;

  update public.posts set body = new_body where id = edited_post;

  if photo_paths is distinct from old_paths then
    delete from public.post_images where post_id = edited_post;
    insert into public.post_images (post_id, path, sort_order)
    select edited_post, t.path, t.position - 1
    from unnest(photo_paths) with ordinality as t (path, position);
    update public.posts set edited_at = now() where id = edited_post;
  end if;
end;
$$;

revoke execute on function public.edit_post(uuid, text, text[])
  from public, anon;
grant execute on function public.edit_post(uuid, text, text[])
  to authenticated;

-- Replies -------------------------------------------------------------------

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
