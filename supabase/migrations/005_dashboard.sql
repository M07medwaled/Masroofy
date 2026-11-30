-- 005_dashboard.sql

create or replace function public.get_dashboard(
  p_month date default date_trunc('month', current_date)::date
)
returns table (
  total_balance numeric,
  month_income numeric,
  month_expense numeric
)
language sql
stable
set search_path = public
as $$
  select
    p.initial_balance + p.total_income_all_time - p.total_expense_all_time,
    coalesce(s.total_income, 0),
    coalesce(s.total_expense, 0)
  from public.profiles p
  left join public.monthly_summaries s
    on s.user_id = p.id
   and s.month_key = date_trunc('month', p_month)::date
  where p.id = (select auth.uid());
$$;

-- Login user can call function
revoke execute on function public.get_dashboard(date) from public, anon;
grant execute on function public.get_dashboard(date) to authenticated;


-- dart 

--  كارت الرصيد
-- final dash = await supabase.rpc('get_dashboard', params: {
--   'p_month': '2026-11-01', // أول يوم في الشهر الحالي، ويتحسب من وقت الموبايل
-- });

-- آخر 5 عمليات
-- final recent = await supabase
--     .from('transactions')
--     .select('id, category_name, category_color, amount, type, description, transaction_date')
--     .order('transaction_date', ascending: false)
--     .order('created_at', ascending: false)
--     .limit(5);