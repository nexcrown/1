-- CARITAS SCHOOL MANAGEMENT DATABASE STARTER
-- Run in a new Supabase project's SQL Editor after reviewing with your technical lead.
-- This is a secure starting schema, not a complete production deployment.
create extension if not exists pgcrypto;

create type public.app_role as enum ('admin','teacher','student','parent','admissions','finance');
create type public.admission_status as enum ('submitted','under_review','approved','rejected','waitlisted');
create type public.result_status as enum ('draft','submitted','approved','published','withdrawn');

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 role public.app_role not null default 'student',
 full_name text not null,
 email text,
 phone text,
 is_active boolean not null default true,
 created_at timestamptz not null default now()
);
create table public.academic_years (
 id uuid primary key default gen_random_uuid(),
 name text not null unique,
 starts_on date,
 ends_on date,
 is_current boolean not null default false
);
create table public.classes (
 id uuid primary key default gen_random_uuid(),
 name text not null,
 level text,
 academic_year_id uuid references public.academic_years(id),
 unique(name, academic_year_id)
);
create table public.subjects (
 id uuid primary key default gen_random_uuid(),
 code text unique,
 name text not null,
 description text
);
create table public.students (
 id uuid primary key default gen_random_uuid(),
 profile_id uuid unique references public.profiles(id),
 admission_number text unique,
 matric_number text unique,
 first_name text not null,
 last_name text not null,
 date_of_birth date,
 class_id uuid references public.classes(id),
 admission_year integer not null,
 admission_approved boolean not null default false,
 created_at timestamptz not null default now()
);
create table public.parents (
 id uuid primary key default gen_random_uuid(),
 profile_id uuid not null references public.profiles(id),
 relationship text
);
create table public.parent_student (
 parent_id uuid references public.parents(id) on delete cascade,
 student_id uuid references public.students(id) on delete cascade,
 primary key(parent_id, student_id)
);
create table public.teacher_assignments (
 id uuid primary key default gen_random_uuid(),
 teacher_profile_id uuid not null references public.profiles(id),
 class_id uuid not null references public.classes(id),
 subject_id uuid not null references public.subjects(id),
 unique(teacher_profile_id,class_id,subject_id)
);
create table public.admissions (
 id uuid primary key default gen_random_uuid(),
 student_name text not null,
 guardian_name text not null,
 email text not null,
 phone text not null,
 class_applied text not null,
 entry_year integer not null,
 message text,
 status public.admission_status not null default 'submitted',
 reviewed_by uuid references public.profiles(id),
 reviewed_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.enrollments (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id),
 class_id uuid not null references public.classes(id),
 academic_year_id uuid not null references public.academic_years(id),
 unique(student_id,academic_year_id)
);
create table public.results (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id),
 subject_id uuid not null references public.subjects(id),
 class_id uuid not null references public.classes(id),
 academic_year_id uuid not null references public.academic_years(id),
 term text not null,
 assessment_score numeric(5,2) check(assessment_score between 0 and 100),
 exam_score numeric(5,2) check(exam_score between 0 and 100),
 total_score numeric(5,2) generated always as (coalesce(assessment_score,0)+coalesce(exam_score,0)) stored,
 grade text,
 teacher_id uuid references public.profiles(id),
 status public.result_status not null default 'draft',
 approved_by uuid references public.profiles(id),
 published_at timestamptz,
 created_at timestamptz not null default now(),
 unique(student_id,subject_id,academic_year_id,term)
);
create table public.attendance (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id),
 class_id uuid not null references public.classes(id),
 attendance_date date not null,
 status text not null check(status in ('present','absent','late','excused')),
 recorded_by uuid references public.profiles(id),
 unique(student_id,attendance_date)
);
create table public.assignments (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 description text,
 class_id uuid references public.classes(id),
 subject_id uuid references public.subjects(id),
 teacher_id uuid references public.profiles(id),
 due_at timestamptz,
 attachment_path text,
 created_at timestamptz not null default now()
);
create table public.assignment_submissions (
 id uuid primary key default gen_random_uuid(),
 assignment_id uuid not null references public.assignments(id),
 student_id uuid not null references public.students(id),
 submission_path text,
 comment text,
 submitted_at timestamptz not null default now(),
 score numeric(5,2),
 teacher_feedback text,
 unique(assignment_id,student_id)
);
create table public.fee_invoices (
 id uuid primary key default gen_random_uuid(),
 student_id uuid not null references public.students(id),
 academic_year_id uuid references public.academic_years(id),
 description text not null,
 amount numeric(12,2) not null check(amount>=0),
 currency char(3) not null default 'NGN',
 due_date date,
 status text not null default 'unpaid' check(status in ('unpaid','part_paid','paid','waived')),
 created_at timestamptz not null default now()
);
create table public.payments (
 id uuid primary key default gen_random_uuid(),
 invoice_id uuid not null references public.fee_invoices(id),
 amount numeric(12,2) not null check(amount>0),
 provider text,
 provider_reference text unique,
 status text not null default 'pending' check(status in ('pending','successful','failed','refunded')),
 paid_at timestamptz,
 created_at timestamptz not null default now()
);
create table public.announcements (
 id uuid primary key default gen_random_uuid(),
 title text not null,
 body text not null,
 audience text not null default 'all',
 published boolean not null default false,
 published_at timestamptz,
 created_by uuid references public.profiles(id),
 created_at timestamptz not null default now()
);
create table public.timetable_entries (
 id uuid primary key default gen_random_uuid(),
 class_id uuid references public.classes(id),
 subject_id uuid references public.subjects(id),
 teacher_id uuid references public.profiles(id),
 day_of_week smallint not null check(day_of_week between 1 and 7),
 starts_at time not null,
 ends_at time not null,
 room text
);
create table public.audit_logs (
 id uuid primary key default gen_random_uuid(),
 actor_id uuid references public.profiles(id),
 action text not null,
 table_name text not null,
 record_id uuid,
 details jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now()
);

-- Role helper. SECURITY DEFINER avoids recursive RLS evaluation on profiles.
create or replace function public.current_app_role()
returns public.app_role language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() and is_active=true limit 1 $$;

-- Matric number generation: call only from trusted server-side admission approval workflow.
create sequence if not exists public.student_matric_seq;
create or replace function public.issue_matric_number(p_student_id uuid)
returns text language plpgsql security definer set search_path=public
as $$
declare s public.students%rowtype; new_number text;
begin
 if public.current_app_role() not in ('admin','admissions') then raise exception 'Not authorised'; end if;
 select * into s from public.students where id=p_student_id for update;
 if not found then raise exception 'Student not found'; end if;
 if not s.admission_approved then raise exception 'Admission must be approved first'; end if;
 if s.matric_number is not null then return s.matric_number; end if;
 new_number := 'CSS/' || s.admission_year::text || '/' || lpad(nextval('public.student_matric_seq')::text,5,'0');
 update public.students set matric_number=new_number where id=p_student_id;
 return new_number;
end $$;

-- Enable RLS on all student-sensitive tables.
alter table public.profiles enable row level security;
alter table public.students enable row level security;
alter table public.parents enable row level security;
alter table public.parent_student enable row level security;
alter table public.admissions enable row level security;
alter table public.results enable row level security;
alter table public.attendance enable row level security;
alter table public.assignments enable row level security;
alter table public.assignment_submissions enable row level security;
alter table public.fee_invoices enable row level security;
alter table public.payments enable row level security;
alter table public.announcements enable row level security;
alter table public.audit_logs enable row level security;
alter table public.teacher_assignments enable row level security;
alter table public.enrollments enable row level security;
alter table public.timetable_entries enable row level security;

-- Baseline policies. Extend carefully for class teachers, linked parents, and admissions workflows.
create policy "profile self or admin read" on public.profiles for select using (id=auth.uid() or public.current_app_role()='admin');
-- Profile changes (especially role, is_active and identity fields) must be made by a trusted admin/server workflow. No self-update policy is granted.
create policy "admin manage students" on public.students for all using (public.current_app_role()='admin' or public.current_app_role()='admissions') with check (public.current_app_role()='admin' or public.current_app_role()='admissions');
create policy "student read own student record" on public.students for select using (profile_id=auth.uid());
create policy "admin manage admissions" on public.admissions for all using (public.current_app_role() in ('admin','admissions')) with check (public.current_app_role() in ('admin','admissions'));
create policy "admin manage results" on public.results for all using (public.current_app_role()='admin') with check (public.current_app_role()='admin');
create policy "assigned teacher read results" on public.results for select using (exists(select 1 from public.teacher_assignments ta join public.profiles p on p.id=ta.teacher_profile_id where p.id=auth.uid() and ta.class_id=results.class_id and ta.subject_id=results.subject_id));
create policy "assigned teacher enter draft results" on public.results for insert with check (public.current_app_role()='teacher' and status in ('draft','submitted') and teacher_id=auth.uid() and exists(select 1 from public.teacher_assignments ta where ta.teacher_profile_id=auth.uid() and ta.class_id=results.class_id and ta.subject_id=results.subject_id));
create policy "assigned teacher update draft results" on public.results for update using (public.current_app_role()='teacher' and status in ('draft','submitted') and teacher_id=auth.uid() and exists(select 1 from public.teacher_assignments ta where ta.teacher_profile_id=auth.uid() and ta.class_id=results.class_id and ta.subject_id=results.subject_id)) with check (public.current_app_role()='teacher' and status in ('draft','submitted') and teacher_id=auth.uid());
create policy "student read published results" on public.results for select using (status='published' and exists(select 1 from public.students s where s.id=student_id and s.profile_id=auth.uid()));
create policy "admin manage attendance" on public.attendance for all using (public.current_app_role()='admin') with check (public.current_app_role()='admin');
create policy "assigned teacher manage attendance" on public.attendance for all using (public.current_app_role()='teacher' and exists(select 1 from public.teacher_assignments ta where ta.teacher_profile_id=auth.uid() and ta.class_id=attendance.class_id)) with check (public.current_app_role()='teacher' and recorded_by=auth.uid() and exists(select 1 from public.teacher_assignments ta where ta.teacher_profile_id=auth.uid() and ta.class_id=attendance.class_id));
create policy "student read own attendance" on public.attendance for select using (exists(select 1 from public.students s where s.id=student_id and s.profile_id=auth.uid()));
create policy "published announcements visible" on public.announcements for select using (published=true);
create policy "admin manage announcements" on public.announcements for all using (public.current_app_role()='admin') with check (public.current_app_role()='admin');
create policy "admin read audit logs" on public.audit_logs for select using (public.current_app_role()='admin');
create policy "admin insert audit logs" on public.audit_logs for insert with check (public.current_app_role()='admin');
create policy "student read own invoices" on public.fee_invoices for select using (exists(select 1 from public.students s where s.id=student_id and s.profile_id=auth.uid()));
create policy "finance admin manage invoices" on public.fee_invoices for all using (public.current_app_role() in ('admin','finance')) with check (public.current_app_role() in ('admin','finance'));
create policy "student read own submissions" on public.assignment_submissions for select using (exists(select 1 from public.students s where s.id=student_id and s.profile_id=auth.uid()));
create policy "student create own submissions" on public.assignment_submissions for insert with check (exists(select 1 from public.students s where s.id=student_id and s.profile_id=auth.uid()));
create policy "authenticated read timetable" on public.timetable_entries for select using (auth.uid() is not null);
create policy "authenticated read subjects classes years" on public.subjects for select using (auth.uid() is not null);
create policy "authenticated read classes" on public.classes for select using (auth.uid() is not null);
create policy "authenticated read academic years" on public.academic_years for select using (auth.uid() is not null);

-- IMPORTANT:
-- 1. Review and complete every policy before production. This starter intentionally denies access where no policy exists.
-- 2. Do not expose service_role keys in HTML/JS.
-- 3. Payment confirmation must be verified server-to-server with the payment provider; never trust browser success.
-- 4. Add parent-specific policies through parent_student; teacher-specific policies through teacher_assignments.
-- 5. Use Supabase Edge Functions/server-side code for approval, account invitation, matric number issuance, and payment webhooks.

-- This is still a starter schema: complete and test parent, finance, teacher, storage and assignment policies before production.
