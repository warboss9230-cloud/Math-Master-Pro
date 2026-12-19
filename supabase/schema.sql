-- Math Master PRO — Supabase schema
-- Run the entire script in Supabase Dashboard > SQL Editor > New query.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'student' check (role in ('student','admin')),
  created_at timestamptz not null default now()
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  class_level int not null check (class_level between 1 and 10),
  question text not null,
  options jsonb not null check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) = 4),
  answer int not null check (answer between 0 and 3),
  topic text not null default 'Maths',
  is_active boolean not null default true,
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now()
);
create index if not exists questions_class_active_idx on public.questions(class_level,is_active);

create table if not exists public.scores (
  id uuid primary key default gen_random_uuid(),
  player_name text not null check (char_length(player_name) between 1 and 24),
  class_level int not null check (class_level between 1 and 10),
  score int not null check (score between 0 and 100),
  correct_answers int not null check (correct_answers between 0 and 10),
  total_questions int not null default 10 check (total_questions = 10),
  created_at timestamptz not null default now()
);
create index if not exists scores_leaderboard_idx on public.scores(score desc,created_at asc);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id,email,role) values(new.id,new.email,'student')
  on conflict (id) do update set email=excluded.email;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.questions enable row level security;
alter table public.scores enable row level security;

drop policy if exists "profiles read own" on public.profiles;
create policy "profiles read own" on public.profiles for select to authenticated using (auth.uid()=id);
drop policy if exists "admins manage profiles" on public.profiles;
create policy "admins manage profiles" on public.profiles for all to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'))
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "anyone reads active questions" on public.questions;
create policy "anyone reads active questions" on public.questions for select to anon,authenticated using (is_active=true);
drop policy if exists "admins insert questions" on public.questions;
create policy "admins insert questions" on public.questions for insert to authenticated
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
drop policy if exists "admins update questions" on public.questions;
create policy "admins update questions" on public.questions for update to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'))
with check (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));
drop policy if exists "admins delete questions" on public.questions;
create policy "admins delete questions" on public.questions for delete to authenticated
using (exists(select 1 from public.profiles p where p.id=auth.uid() and p.role='admin'));

drop policy if exists "public can submit scores" on public.scores;
create policy "public can submit scores" on public.scores for insert to anon,authenticated
with check (char_length(player_name) between 1 and 24 and score between 0 and 100 and class_level between 1 and 10);
drop policy if exists "public can read leaderboard" on public.scores;
create policy "public can read leaderboard" on public.scores for select to anon,authenticated using (true);

-- After creating your admin account in Authentication > Users, copy its UUID
-- and run: update public.profiles set role='admin' where id='PASTE-ADMIN-USER-UUID';
