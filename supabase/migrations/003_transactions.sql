-- 003_transactions.sql

create table public.transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references public.profiles(id) on delete cascade,
  category_id uuid references public.categories(id) on delete set null,
  category_name text not null,
  category_color text not null,
  amount numeric(12,2) not null check (amount > 0),
  type public.txn_type not null,
  description text not null default '',
  transaction_date date not null default current_date,
  month_key date generated always as (
    make_date(extract(year from transaction_date)::int,
              extract(month from transaction_date)::int, 1)
  ) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index transactions_user_date_idx on public.transactions(user_id, transaction_date desc);
create index transactions_user_month_idx on public.transactions(user_id, month_key);
create index transactions_category_idx on public.transactions(category_id);

create trigger transactions_set_updated_at
before update on public.transactions
for each row execute function public.set_updated_at();

-- نسخ اسم ولون الـ category + مطابقة النوع
create or replace function public.transactions_before_write()
returns trigger language plpgsql as $$
declare
  cat public.categories;
begin
  --
  if new.category_id is null then
    if tg_op = 'INSERT' then
      raise exception 'category_id is required';
    end if;
    return new;
  end if;

  if tg_op = 'INSERT'
     or new.category_id is distinct from old.category_id
     or new.type is distinct from old.type then

    select * into cat from public.categories
    where id = new.category_id and user_id = new.user_id;

    if not found then
      raise exception 'category not found';
    end if;

    if cat.type <> new.type then
      raise exception 'transaction type (%) must match category type (%)', new.type, cat.type;
    end if;

    -- النسخة بتتاخد وقت التسجيل أو لما الـ category تتغير
    if tg_op = 'INSERT' or new.category_id is distinct from old.category_id then
      new.category_name := cat.name;
      new.category_color := cat.color;
    end if;
  end if;

  return new;
end $$;

create trigger transactions_before_write
before insert or update on public.transactions
for each row execute function public.transactions_before_write();

-- منع تغيير نوع الـ category 
create or replace function public.categories_block_type_change()
returns trigger language plpgsql as $$
begin
  if new.type is distinct from old.type
     and exists (select 1 from public.transactions where category_id = old.id) then
    raise exception 'cannot change type of a category that has transactions';
  end if;
  return new;
end $$;

create trigger categories_block_type_change
before update of type on public.categories
for each row execute function public.categories_block_type_change();

-- Auth Rules
alter table public.transactions enable row level security;

create policy "transactions_select_own" on public.transactions
  for select to authenticated using (user_id = (select auth.uid()));

create policy "transactions_insert_own" on public.transactions
  for insert to authenticated with check (user_id = (select auth.uid()));

create policy "transactions_update_own" on public.transactions
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "transactions_delete_own" on public.transactions
  for delete to authenticated using (user_id = (select auth.uid()));

-- اليوزر يكتب الأعمدة دي بس (الاسم واللون والشهر بيتحسبوا تلقائي)
revoke insert, update on public.transactions from authenticated;
grant insert (category_id, amount, type, description, transaction_date)
  on public.transactions to authenticated;
grant update (category_id, amount, type, description, transaction_date)
  on public.transactions to authenticated;