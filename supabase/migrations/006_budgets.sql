-- 006_budgets.sql

-- Stores monthly spending limits per user (one budget per user per month).
create table public.budgets (
  user_id uuid not null references public.profiles(id) on delete cascade,
  month_key date not null,
  amount numeric(12,2) not null check (amount > 0),
  warning_sent boolean not null default false,
  exceeded_sent boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (user_id, month_key)
);

-- Enables Row Level Security to protect user budget data.
alter table public.budgets enable row level security;

-- Allows authenticated users to manage only their own budgets.
create policy "budgets_all_own" on public.budgets
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Resets alert flags when the budget amount is updated and updates updated_at.
create or replace function public.reset_budget_flags_on_update()
returns trigger language plpgsql as $$
begin
  if new.amount is distinct from old.amount then
    new.warning_sent := false;
    new.exceeded_sent := false;
  end if;
  new.updated_at := now();
  return new;
end $$;

create trigger budgets_before_update
before update on public.budgets
for each row execute function public.reset_budget_flags_on_update();
