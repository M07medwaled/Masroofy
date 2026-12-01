-- 007_notifications.sql

-- Stores user notifications for budget warnings, budget exceeded alerts, daily reminders, and monthly summaries.
create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null check (type in ('budgetWarning', 'budgetExceeded', 'dailyReminder', 'monthlySummary')),
  title text not null,
  body text not null,
  is_read boolean not null default false,
  created_at timestamptz not null default now()
);

-- Enables Row Level Security to protect user notifications.
alter table public.notifications enable row level security;

-- Allows authenticated users to view only their own notifications.
create policy "notifications_select_own" on public.notifications
  for select to authenticated
  using (user_id = (select auth.uid()));

-- Allows authenticated users to update only their own notifications.
create policy "notifications_update_own" on public.notifications
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Restricts user updates strictly to the is_read column.
revoke update on public.notifications from authenticated;
grant update (is_read) on public.notifications to authenticated;

-- Enables Realtime on notifications table so the app listens for new alerts instantly.
alter publication supabase_realtime add table public.notifications;

-- Trigger function to check budget thresholds (80% warning & 100% exceeded) when monthly_summaries updates.
create or replace function public.check_budget_alerts()
returns trigger
language plpgsql
security definer set search_path = public
as $$
declare
  v_budget record;
  v_alerts_enabled boolean;
  v_ratio numeric;
begin
  if new.total_expense <= 0 then
    return new;
  end if;

  select budget_alerts_enabled into v_alerts_enabled
  from public.profiles
  where id = new.user_id;

  if v_alerts_enabled is not true then
    return new;
  end if;

  select * into v_budget
  from public.budgets
  where user_id = new.user_id and month_key = new.month_key;

  if not found then
    return new;
  end if;

  v_ratio := new.total_expense / v_budget.amount;

  if v_ratio >= 1.0 and v_budget.exceeded_sent = false then
    insert into public.notifications (user_id, type, title, body)
    values (
      new.user_id,
      'budgetExceeded',
      'تجاوزت الميزانية الشهرية!',
      'مصروفاتك هذا الشهر (' || new.total_expense || ' ج.م) تخطت الميزانية المحددة (' || v_budget.amount || ' ج.م).'
    );

    update public.budgets
    set exceeded_sent = true, warning_sent = true
    where user_id = new.user_id and month_key = new.month_key;

  elsif v_ratio >= 0.8 and v_ratio < 1.0 and v_budget.warning_sent = false then
    insert into public.notifications (user_id, type, title, body)
    values (
      new.user_id,
      'budgetWarning',
      'اقتربت من حد الميزانية (80%)',
      'لقد استهلكت ' || round(v_ratio * 100) || '% من ميزانية الشهر (' || new.total_expense || ' من أصل ' || v_budget.amount || ' ج.م).'
    );

    update public.budgets
    set warning_sent = true
    where user_id = new.user_id and month_key = new.month_key;
  end if;

  return new;
end $$;

create trigger trg_check_budget_alerts
after insert or update of total_expense on public.monthly_summaries
for each row execute function public.check_budget_alerts();

-- Function to generate end-of-month financial summary notifications for opted-in users.
create or replace function public.generate_monthly_summaries_notifications()
returns void
language plpgsql
security definer set search_path = public
as $$
declare
  v_current_month date := date_trunc('month', current_date)::date;
begin
  insert into public.notifications (user_id, type, title, body)
  select 
    p.id,
    'monthlySummary',
    'ملخصك المالي الشهري',
    'إجمالي دخلك هذا الشهر: ' || coalesce(ms.total_income, 0) || ' ج.م، وإجمالي مصروفاتك: ' || coalesce(ms.total_expense, 0) || ' ج.م.'
  from public.profiles p
  left join public.monthly_summaries ms 
    on ms.user_id = p.id and ms.month_key = v_current_month
  where p.monthly_summary_enabled = true;
end $$;

-- Schedules the monthly summary job to run at 23:55 on the last day of every month.
-- Note: Ensure pg_cron extension is enabled in Supabase before running this migration.
create extension if not exists pg_cron;

select cron.schedule(
  'monthly-financial-summary',
  '55 23 28-31 * *',
  $$
  select public.generate_monthly_summaries_notifications()
  where extract(day from (current_date + interval '1 day')) = 1;
  $$
);
