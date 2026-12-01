-- ============================================================================
-- SmartSpark — clean schema for student LRN + Gmail accounts
-- Paste into the Supabase SQL Editor and Run. Safe to re-run (idempotent).
--
-- WARNING: This DROPS existing `students`, `teachers`, `game_sessions`,
-- `student_badges`. Back up any data you need before running on real data.
-- ============================================================================

create extension if not exists "pgcrypto";

-- ----------------------------------------------------------------------------
-- Clean slate
-- ----------------------------------------------------------------------------
drop table if exists public.student_badges cascade;
drop table if exists public.game_sessions  cascade;
drop table if exists public.students       cascade;
drop table if exists public.teachers       cascade;

-- ----------------------------------------------------------------------------
-- teachers — linked 1:1 to a Supabase Auth user (email + password login)
-- ----------------------------------------------------------------------------
create table public.teachers (
  id           uuid primary key references auth.users(id) on delete cascade,
  email        text not null,
  full_name    text not null default 'Teacher',
  school_name  text not null default 'East Bunawan Central Elementary',
  section      text not null default 'Grade 6',
  created_at   timestamptz not null default now()
);

-- ----------------------------------------------------------------------------
-- students — custom accounts (NOT Supabase Auth). Login = LRN **or** Gmail + password.
--   * lrn    : 12 digits, optional if email is provided
--   * email  : Gmail address, optional if lrn is provided
--   * at least one of lrn/email must be present (CHECK)
--   * at least one unique index on each identifier
--   * password stored plaintext (matches current app behavior; see note below)
-- ----------------------------------------------------------------------------
create table public.students (
  id            uuid primary key default gen_random_uuid(),
  teacher_id    uuid references public.teachers(id) on delete set null,
  lrn           text,                                   -- 12-digit, nullable
  email         text,                                   -- Gmail, nullable
  full_name     text not null,
  password      text not null,                          -- plaintext (see security note)
  grade_level   text not null default 'Grade 6',
  section       text not null default 'Grade 6',
  total_xp      integer not null default 0,
  current_rank  text not null default 'Scholar',
  created_at    timestamptz not null default now(),

  -- at least one login identifier
  constraint students_identifier_required
    check ( (lrn is not null and lrn <> '') or (email is not null and email <> '') ),

  -- LRN must be exactly 12 digits when present
  constraint students_lrn_format
    check ( lrn is null or lrn = '' or lrn ~ '^[0-9]{12}$' ),

  -- basic email shape when present; lowercased
  constraint students_email_format
    check ( email is null or email = '' or email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$' )
);

-- normalize email to lowercase automatically
create or replace function public.students_normalize_email()
returns trigger language plpgsql as $$
begin
  if new.email is not null then
    new.email := lower(trim(new.email));
    if new.email = '' then new.email := null; end if;
  end if;
  if new.lrn is not null then
    new.lrn := trim(new.lrn);
    if new.lrn = '' then new.lrn := null; end if;
  end if;
  return new;
end $$;

drop trigger if exists students_normalize_email on public.students;
create trigger students_normalize_email
  before insert or update on public.students
  for each row execute function public.students_normalize_email();

-- unique identifiers (partial: allow NULLs, allow empty string to be unused)
create unique index students_lrn_unique
  on public.students (lrn) where lrn is not null and lrn <> '';
create unique index students_email_unique
  on public.students (email) where email is not null and email <> '';
create index students_teacher_id_idx on public.students (teacher_id);

-- ----------------------------------------------------------------------------
-- game_sessions — one row per completed game; synced by the app
-- ----------------------------------------------------------------------------
create table public.game_sessions (
  id             uuid primary key default gen_random_uuid(),
  student_id     uuid not null references public.students(id) on delete cascade,
  total_xp       integer not null default 0,
  rank           text,
  completed_at   timestamptz not null default now(),
  session_data   jsonb
);
create index game_sessions_student_idx on public.game_sessions (student_id);
create index game_sessions_completed_idx on public.game_sessions (completed_at desc);

-- ----------------------------------------------------------------------------
-- student_badges — badges earned
-- ----------------------------------------------------------------------------
create table public.student_badges (
  student_id   uuid not null references public.students(id) on delete cascade,
  badge_id     text not null,
  earned_at    timestamptz not null default now(),
  primary key (student_id, badge_id)
);

-- ============================================================================
-- Row Level Security
-- ============================================================================
alter table public.teachers       enable row level security;
alter table public.students       enable row level security;
alter table public.game_sessions  enable row level security;
alter table public.student_badges enable row level security;

-- ---- teachers: a teacher sees/edits only their own row ----
drop policy if exists teachers_self_select on public.teachers;
create policy teachers_self_select on public.teachers
  for select using ( auth.uid() = id );

drop policy if exists teachers_self_insert on public.teachers;
create policy teachers_self_insert on public.teachers
  for insert with check ( auth.uid() = id );

drop policy if exists teachers_self_update on public.teachers;
create policy teachers_self_update on public.teachers
  for update using ( auth.uid() = id );

-- ---- students ----
-- Teachers manage ONLY the students they own.
drop policy if exists students_teacher_select on public.students;
create policy students_teacher_select on public.students
  for select using ( auth.uid() = teacher_id );

drop policy if exists students_teacher_insert on public.students;
create policy students_teacher_insert on public.students
  for insert with check ( auth.uid() = teacher_id );

drop policy if exists students_teacher_update on public.students;
create policy students_teacher_update on public.students
  for update using ( auth.uid() = teacher_id );

drop policy if exists students_teacher_delete on public.students;
create policy students_teacher_delete on public.students
  for delete using ( auth.uid() = teacher_id );

-- !!! SECURITY TRADE-OFF FOR STUDENT LOGIN !!!
-- Student login uses the anonymous (`anon`) key, NOT a Supabase Auth session,
-- so a `students` row can't be matched to auth.uid(). The app currently does:
--     select * from students where (lrn = X or email = X) and password = Y
-- For that to work WITHOUT exposing every student's row + plaintext password
-- to anyone holding the anon key, do ONE of the following (see note below):
--   (A) SECURITY DEFINER RPC  -> recommended
--   (B) permissive anon select policy -> simple but leaks data
--
-- (B) simplest (matches the app's current behavior; accepts the risk):
drop policy if exists students_anon_login_select on public.students;
create policy students_anon_login_select on public.students
  for select using ( true );   -- <-- TIGHTEN THIS; see note (A)

-- ---- game_sessions / student_badges: teachers read; student inserts own ----
drop policy if exists sessions_teacher_select on public.game_sessions;
create policy sessions_teacher_select on public.game_sessions
  for select using (
    exists (select 1 from public.students s
            where s.id = game_sessions.student_id and s.teacher_id = auth.uid())
  );

drop policy if exists sessions_anon_insert on public.game_sessions;
create policy sessions_anon_insert on public.game_sessions
  for insert with check ( true );   -- student games use anon key; tighten later

drop policy if exists badges_teacher_select on public.student_badges;
create policy badges_teacher_select on public.student_badges
  for select using (
    exists (select 1 from public.students s
            where s.id = student_badges.student_id and s.teacher_id = auth.uid())
  );

drop policy if exists badges_anon_insert on public.student_badges;
create policy badges_anon_insert on public.student_badges
  for insert with check ( true );

-- ============================================================================
-- (A) RECOMMENDED, secure alternative to policy (B):
-- Replace policy `students_anon_login_select` with a SECURITY DEFINER RPC that
-- never returns the password. Then change the app to call rpc('student_login').
--
--   drop policy if exists students_anon_login_select on public.students;
--   -- remove anon read access entirely
--
--   create or replace function public.student_login(p_identifier text, p_password text)
--   returns jsonb language plpgsql security definer set search_path = public as $$
--   declare r public.students;
--   begin
--     select * into r from public.students
--     where (lrn = trim(p_identifier) or email = lower(trim(p_identifier)))
--       and password = p_password
--     limit 1;
--     if not found then return null; end if;
--     return jsonb_build_object(
--       'id', r.id, 'lrn', r.lrn, 'email', r.email, 'full_name', r.full_name,
--       'role', 'student', 'total_xp', r.total_xp, 'current_rank', r.current_rank
--     ); -- note: NO password in the response
--   end $$;
--
--   grant execute on function public.student_login(text, text) to anon;
-- ============================================================================

-- SECURITY NOTE (read me):
-- * Student `password` is PLAINTEXT here to match the app's current behavior.
--   You chose to keep plaintext. Real production should hash (pgcrypto bcrypt)
--   + verify inside a SECURITY DEFINER RPC. Not applied in this script.
-- * The publishable/anon key is embedded in the app, so anything readable by
--   `anon` is effectively public. Policy (B) exposes `students.password`.
--   Strongly consider switching the app to RPC (A).
