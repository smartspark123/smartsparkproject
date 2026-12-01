-- Migration: allow students to log in with LRN and/or Gmail.
--
-- Requirements for the new flow:
--   * `students.email` (Gmail) column exists and is unique when set.
--   * `students.lrn` is no longer mandatory, because a student may be created
--     with only a Gmail address.
--   * LRN uniqueness still holds when an LRN is provided.
--
-- Run this in the Supabase SQL editor (or via `supabase db push`).

-- 1. Gmail/email column.
ALTER TABLE public.students
    ADD COLUMN IF NOT EXISTS email text;

-- Unique Gmail per student (partial index so NULLs are allowed).
CREATE UNIQUE INDEX IF NOT EXISTS students_email_unique
    ON public.students (lower(email))
    WHERE email IS NOT NULL AND email <> '';

-- Normalize existing rows to lowercase for case-insensitive matching.
UPDATE public.students SET email = lower(email) WHERE email IS NOT NULL;

-- 2. LRN becomes optional when a Gmail is supplied.
--    First make sure no row would be left with neither identifier.
--    Adjust/set LRNs first if this reports offending rows.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM public.students
        WHERE (lrn IS NULL OR lrn = '') AND (email IS NULL OR email = '')
    ) THEN
        ALTER TABLE public.students ALTER COLUMN lrn DROP NOT NULL;
    ELSE
        RAISE NOTICE 'Some students have neither LRN nor email; fill one in, then re-run.';
    END IF;
END $$;

-- Keep LRN unique when present (partial unique index).
CREATE UNIQUE INDEX IF NOT EXISTS students_lrn_unique
    ON public.students (lrn)
    WHERE lrn IS NOT NULL AND lrn <> '';

-- 3. Reminder about access control (review separately, NOT auto-applied):
--
--   * Students are NOT Supabase Auth users; they are matched by plaintext
--     `lrn`/`email` + `password` on this table. Student passwords are stored
--     in plaintext (per current app behavior). Ensure RLS policies on
--     `students` do not expose the `password` column to the `anon` role, or
--     revoke direct reads and expose a SECURITY DEFINER RPC for login.
--   * The teacher "Add Student" flow inserts with `teacher_id` =
--     auth.uid(); confirm the insert policy permits teachers to insert rows
--     where teacher_id = auth.uid().
