-- Recetario oftalmológico independiente | PostgreSQL / Supabase
-- Aplicar en Supabase SQL Editor antes de configurar el frontend.
create extension if not exists pgcrypto;

create table if not exists public.institutions (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  contact text,
  logo_url text,
  black_logo_url text,
  created_at timestamptz not null default now()
);

create table if not exists public.doctors (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete cascade,
  full_name text not null,
  license_number text,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (institution_id, full_name, license_number),
  unique (id, institution_id)
);

create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  institution_id uuid not null references public.institutions(id) on delete cascade,
  doctor_id uuid references public.doctors(id) on delete set null,
  role text not null default 'doctor' check (role in ('doctor','admin')),
  capture_only boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.prescriptions (
  id uuid primary key default gen_random_uuid(),
  institution_id uuid not null references public.institutions(id) on delete restrict,
  created_by uuid not null references auth.users(id) on delete restrict,
  doctor_id uuid not null references public.doctors(id) on delete restrict,
  patient_name text not null,
  birth_date date,
  prescription_date date not null default current_date,
  od_sph numeric(5,2), od_cyl numeric(5,2), od_axis smallint check (od_axis between 0 and 180), od_add numeric(5,2), od_va text,
  oi_sph numeric(5,2), oi_cyl numeric(5,2), oi_axis smallint check (oi_axis between 0 and 180), oi_add numeric(5,2), oi_va text,
  pd numeric(5,2), prism text, lens_type text,
  od_diagnoses text[] not null default '{}', oi_diagnoses text[] not null default '{}',
  od_other text, oi_other text,
  observations text,
  created_at timestamptz not null default now(),
  constraint patient_name_nonempty check (length(trim(patient_name)) > 0),
  constraint doctor_same_institution foreign key (doctor_id, institution_id) references public.doctors(id, institution_id)
);

create index if not exists prescriptions_institution_date_idx on public.prescriptions(institution_id, prescription_date desc);
create index if not exists prescriptions_patient_name_idx on public.prescriptions(institution_id, lower(patient_name));
create index if not exists prescriptions_doctor_date_idx on public.prescriptions(doctor_id, prescription_date desc);

create schema if not exists private;
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated;

create or replace function private.current_institution_id()
returns uuid language sql stable security definer set search_path = ''
as $$ select p.institution_id from public.profiles p where p.user_id = (select auth.uid()) and (select auth.uid()) is not null $$;
create or replace function private.is_institution_admin()
returns boolean language sql stable security definer set search_path = ''
as $$ select exists(select 1 from public.profiles p where p.user_id = (select auth.uid()) and p.role = 'admin' and (select auth.uid()) is not null) $$;
create or replace function private.bootstrap_capture_profile()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare v_institution_id uuid;
begin
  if new.is_anonymous is true then
    select i.id into v_institution_id from public.institutions i order by i.created_at asc limit 1;
    if v_institution_id is not null then
      insert into public.profiles (user_id, institution_id, doctor_id, role, capture_only)
      values (new.id, v_institution_id, null, 'doctor', true)
      on conflict (user_id) do nothing;
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.current_institution_id() from public;
revoke all on function private.is_institution_admin() from public;
revoke all on function private.bootstrap_capture_profile() from public, anon, authenticated;
grant execute on function private.current_institution_id() to authenticated;
grant execute on function private.is_institution_admin() to authenticated;

alter table public.institutions enable row level security;
alter table public.doctors enable row level security;
alter table public.profiles enable row level security;
alter table public.prescriptions enable row level security;

create policy "institution members read institution" on public.institutions for select to authenticated
  using (id = (select private.current_institution_id()));
create policy "institution admins update institution" on public.institutions for update to authenticated
  using (id = (select private.current_institution_id()) and (select private.is_institution_admin()))
  with check (id = (select private.current_institution_id()) and (select private.is_institution_admin()));

create policy "members read doctors in institution" on public.doctors for select to authenticated
  using (institution_id = (select private.current_institution_id()));
create policy "admins manage doctors in institution" on public.doctors for all to authenticated
  using (institution_id = (select private.current_institution_id()) and (select private.is_institution_admin()))
  with check (institution_id = (select private.current_institution_id()) and (select private.is_institution_admin()));
create policy "users read own profile; admins read institution profiles" on public.profiles for select to authenticated
  using (user_id = (select auth.uid()) or (institution_id = (select private.current_institution_id()) and (select private.is_institution_admin())));
create policy "admins manage institution profiles" on public.profiles for all to authenticated
  using (institution_id = (select private.current_institution_id()) and (select private.is_institution_admin()))
  with check (institution_id = (select private.current_institution_id()) and (select private.is_institution_admin()));
create policy "members read prescriptions in institution" on public.prescriptions for select to authenticated
  using (institution_id = (select private.current_institution_id()));
create policy "members insert prescriptions in institution" on public.prescriptions for insert to authenticated
  with check (institution_id = (select private.current_institution_id()) and created_by = (select auth.uid()));
create policy "members update prescriptions in institution" on public.prescriptions for update to authenticated
  using (institution_id = (select private.current_institution_id()))
  with check (institution_id = (select private.current_institution_id()));
create policy "capture users cannot read prescription history" on public.prescriptions as restrictive for select to authenticated
  using ((select auth.jwt()->>'is_anonymous') is distinct from 'true');
create policy "capture users cannot update prescriptions" on public.prescriptions as restrictive for update to authenticated
  using ((select auth.jwt()->>'is_anonymous') is distinct from 'true')
  with check ((select auth.jwt()->>'is_anonymous') is distinct from 'true');
-- Deliberately no DELETE policy: routine users cannot permanently erase clinical records.

create trigger bootstrap_capture_profile after insert on auth.users
  for each row execute function private.bootstrap_capture_profile();

grant usage on schema public to authenticated;
grant select, insert, update on public.prescriptions to authenticated;
grant select on public.doctors, public.profiles, public.institutions to authenticated;
grant update on public.institutions to authenticated;
grant insert, update, delete on public.doctors, public.profiles to authenticated;









