-- IEUM / HUFS exchange community schema. Run in Supabase SQL Editor.
create extension if not exists pgcrypto;

-- Enforce @hufs.ac.kr at the database boundary, not only in the UI.
create or replace function public.enforce_hufs_email()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if new.email is null or lower(new.email) !~ '^[^@]+@hufs\.ac\.kr$' then
    raise exception 'Only @hufs.ac.kr email addresses may register.';
  end if;
  return new;
end;
$$;
drop trigger if exists hufs_email_guard on auth.users;
create trigger hufs_email_guard before insert or update of email on auth.users
for each row execute function public.enforce_hufs_email();

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  display_name text not null default '외대생',
  avatar_url text,
  created_at timestamptz not null default now(),
  constraint profiles_hufs_email check (lower(email) ~ '^[^@]+@hufs\.ac\.kr$')
);
create or replace function public.create_profile_for_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles(id,email,display_name)
  values(new.id,new.email,coalesce(new.raw_user_meta_data->>'display_name','외대생'))
  on conflict (id) do update set email=excluded.email;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile after insert on auth.users
for each row execute function public.create_profile_for_user();

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  category text not null check (category in ('준비 노하우','현지 생활','학교 정보','질문 있어요')),
  country text not null default '공통',
  title text not null check (char_length(title) between 3 and 90),
  excerpt text not null check (char_length(excerpt) between 1 and 10000),
  author_name text not null default '외대생',
  tag text not null default '이야기',
  likes_count integer not null default 0 check (likes_count >= 0),
  comments_count integer not null default 0 check (comments_count >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists posts_created_at_idx on public.posts(created_at desc);
create index if not exists posts_country_idx on public.posts(country);

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
create policy "verified HUFS users can read profiles" on public.profiles
for select to authenticated using (lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$');
create policy "users can update own profile" on public.profiles
for update to authenticated using (id=auth.uid() and lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$')
with check (id=auth.uid() and lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$');
create policy "verified HUFS users can read posts" on public.posts
for select to authenticated using (lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$');
create policy "verified HUFS users can create posts" on public.posts
for insert to authenticated with check (user_id=auth.uid() and lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$');
create policy "authors can update own posts" on public.posts
for update to authenticated using (user_id=auth.uid() and lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$')
with check (user_id=auth.uid() and lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$');
create policy "authors can delete own posts" on public.posts
for delete to authenticated using (user_id=auth.uid() and lower(auth.jwt()->>'email') ~ '^[^@]+@hufs\.ac\.kr$');

grant usage on schema public to authenticated;
grant select, update on public.profiles to authenticated;
grant select, insert, update, delete on public.posts to authenticated;
