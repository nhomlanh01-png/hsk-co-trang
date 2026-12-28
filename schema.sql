-- HSK Cổ Trang — Supabase schema
-- Run this whole file in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  email text not null default '',
  role text not null default 'student' check (role in ('student','admin')),
  created_at timestamptz not null default now()
);

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles(id, full_name, email, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''), coalesce(new.email,''), 'student')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  exam_title text not null,
  score integer not null default 0 check (score between 0 and 100),
  total_questions integer not null default 0,
  status text not null default 'submitted' check (status in ('submitted')),
  submitted_at timestamptz not null default now()
);

create table if not exists public.attempt_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.attempts(id) on delete cascade,
  question_id text not null,
  question_text text not null,
  answer_given text not null default '',
  answer_correct text not null,
  is_correct boolean not null default false,
  explanation text not null default '',
  pinyin text not null default '',
  translation text not null default ''
);

alter table public.profiles enable row level security;
alter table public.attempts enable row level security;
alter table public.attempt_answers enable row level security;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select exists(select 1 from public.profiles where id = auth.uid() and role = 'admin');
$$;

drop policy if exists "profile self or admin read" on public.profiles;
create policy "profile self or admin read" on public.profiles
for select to authenticated using (id = auth.uid() or public.is_admin());

drop policy if exists "profile self update name only" on public.profiles;
create policy "profile self update name only" on public.profiles
for update to authenticated using (id = auth.uid()) with check (id = auth.uid() and role = 'student');

drop policy if exists "student insert own attempt" on public.attempts;
create policy "student insert own attempt" on public.attempts
for insert to authenticated with check (user_id = auth.uid());

drop policy if exists "student or admin read attempts" on public.attempts;
create policy "student or admin read attempts" on public.attempts
for select to authenticated using (user_id = auth.uid() or public.is_admin());

drop policy if exists "student insert own answers" on public.attempt_answers;
create policy "student insert own answers" on public.attempt_answers
for insert to authenticated with check (
  exists(select 1 from public.attempts a where a.id = attempt_id and a.user_id = auth.uid())
);

drop policy if exists "student or admin read answers" on public.attempt_answers;
create policy "student or admin read answers" on public.attempt_answers
for select to authenticated using (
  exists(select 1 from public.attempts a where a.id = attempt_id and (a.user_id = auth.uid() or public.is_admin()))
);

-- Create the Admin account in Authentication first, then replace the email below.
-- Never expose the Supabase service_role key in frontend code.
-- UPDATE public.profiles SET role='admin' WHERE id=(SELECT id FROM auth.users WHERE email='admin@hskcotrang.vn');
