
-- 001_profiles.sql

-- Shared function used by tables to automatically update updated_at before each update.
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

-- Stores user profile information, initial balance, financial summaries, and app preferences.
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null default '',
  initial_balance numeric(12,2) not null default 0,
  total_income_all_time numeric(12,2) not null default 0,
  total_expense_all_time numeric(12,2) not null default 0,
  daily_reminder_enabled boolean not null default false,
  daily_reminder_time time not null default '21:00',
  budget_alerts_enabled boolean not null default true,
  monthly_summary_enabled boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Automatically updates updated_at whenever a profile is modified.
create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- Creates a profile automatically whenever a new user signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, name, initial_balance)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'name', ''),
    coalesce((new.raw_user_meta_data->>'initial_balance')::numeric, 0)
  );
  return new;
end $$;

-- Executes handle_new_user after a new record is inserted into auth.users.
create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();

-- Enables Row Level Security to protect user profile data.
alter table public.profiles enable row level security;

-- Allows authenticated users to view only their own profile.
create policy "profiles_select_own" on public.profiles
  for select to authenticated
  using (id = (select auth.uid()));

-- Allows authenticated users to update only their own profile.
create policy "profiles_update_own" on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Restricts user updates to editable profile fields.
-- Financial summary columns can only be modified by database triggers.
revoke update on public.profiles from authenticated;
grant update (name, initial_balance, daily_reminder_enabled, daily_reminder_time,
              budget_alerts_enabled, monthly_summary_enabled)
  on public.profiles to authenticated;
