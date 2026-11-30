-- 004_monthly_summaries.sql

create table public.monthly_summaries (
  user_id uuid not null references public.profiles(id) on delete cascade,
  month_key date not null,
  total_income numeric(12,2) not null default 0,
  total_expense numeric(12,2) not null default 0,
  transaction_count integer not null default 0,
  updated_at timestamptz not null default now(),
  primary key (user_id, month_key)
);


alter table public.monthly_summaries enable row level security;

create policy "summaries_select_own" on public.monthly_summaries
  for select to authenticated
  using (user_id = (select auth.uid()));

revoke all on public.monthly_summaries from anon, authenticated;
grant select on public.monthly_summaries to authenticated;

create or replace function public.apply_txn_delta(
  p_user uuid, p_month date, p_type public.txn_type, p_amount numeric, p_sign int
) returns void
language plpgsql
security definer set search_path = public
as $$
declare
  inc numeric := 0;
  exp numeric := 0;
begin
  if not exists (select 1 from public.profiles where id = p_user) then
    return;
  end if;

  if p_type = 'income' then inc := p_amount * p_sign;
  else exp := p_amount * p_sign;
  end if;

  insert into public.monthly_summaries
    (user_id, month_key, total_income, total_expense, transaction_count)
  values (p_user, p_month, inc, exp, p_sign)
  on conflict (user_id, month_key) do update set
    total_income = monthly_summaries.total_income + excluded.total_income,
    total_expense = monthly_summaries.total_expense + excluded.total_expense,
    transaction_count = monthly_summaries.transaction_count + excluded.transaction_count,
    updated_at = now();

  update public.profiles set
    total_income_all_time = total_income_all_time + inc,
    total_expense_all_time = total_expense_all_time + exp
  where id = p_user;
end $$;

create or replace function public.transactions_after_write()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    perform public.apply_txn_delta(new.user_id, new.month_key, new.type, new.amount, 1);

  elsif tg_op = 'DELETE' then
    perform public.apply_txn_delta(old.user_id, old.month_key, old.type, old.amount, -1);

  else -- UPDATE: لو المبلغ أو النوع أو الشهر اتغيروا، نشيل القديم ونضيف الجديد
    if old.amount is distinct from new.amount
       or old.type is distinct from new.type
       or old.month_key is distinct from new.month_key then
      perform public.apply_txn_delta(old.user_id, old.month_key, old.type, old.amount, -1);
      perform public.apply_txn_delta(new.user_id, new.month_key, new.type, new.amount, 1);
    end if;
  end if;
  return null;
end $$;

create trigger transactions_after_write
after insert or update or delete on public.transactions
for each row execute function public.transactions_after_write();