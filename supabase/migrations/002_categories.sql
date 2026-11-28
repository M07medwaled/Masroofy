-- 002_categories.sql

-- Defines income/expense transaction types.
create type public.txn_type as enum ('income', 'expense');

-- Stores user-owned transaction categories.
create table public.categories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references public.profiles(id) on delete cascade,
  name text not null check (char_length(trim(name)) > 0),
  type public.txn_type not null,
  color text not null check (color ~ '^#[0-9A-Fa-f]{6}$'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Indexes categories by user.
create index categories_user_id_idx on public.categories(user_id);

-- Automatically updates updated_at before each update.
create trigger categories_set_updated_at
before update on public.categories
for each row execute function public.set_updated_at();

-- Enables Row Level Security.
alter table public.categories enable row level security;

-- Allows users to access only their own categories.
create policy "categories_select_own" on public.categories
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "categories_insert_own" on public.categories
  for insert to authenticated
  with check (user_id = (select auth.uid()));

create policy "categories_update_own" on public.categories
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "categories_delete_own" on public.categories
  for delete to authenticated
  using (user_id = (select auth.uid()));