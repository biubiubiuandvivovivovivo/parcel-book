-- 包裹单号本 / Parcel Book — Supabase schema
-- 在 Supabase SQL Editor 中运行一次 / Run once in the Supabase SQL Editor.

-- ① 包裹表 / Parcels table
create table public.parcels (
  id         uuid primary key default gen_random_uuid(),
  no         text not null default '—',                   -- 单号 / tracking number
  what       text not null default '',                    -- 物品 / item
  way        text not null default '快递',                 -- 方式 / method (快递, 转运, 朋友代带, 其他)
  car        text not null default '',                    -- 快递/转运公司 / carrier
  who        text not null default '',                    -- 相关的人 / person involved
  date       date,                                        -- 日期 / date
  st         smallint not null default 0 check (st in (0,1,2)), -- 0 待取 to pick up · 1 运输中 in transit · 2 已签收 delivered
  code       text not null default '',                    -- 取件码 / pickup code
  station    text not null default '',                    -- 驿站 / pickup point
  note       text not null default '',                    -- 备注 / note
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- ② 白名单 / Allow-list of emails
create table public.allowed_emails (
  email text primary key
);

-- ③ 行级安全 / Row Level Security
alter table public.parcels enable row level security;
alter table public.allowed_emails enable row level security;

create or replace function public.is_allowed()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.allowed_emails
    where lower(email) = lower(auth.jwt() ->> 'email')
  );
$$;

create policy "allow-list select" on public.parcels
  for select to authenticated using (public.is_allowed());
create policy "allow-list insert" on public.parcels
  for insert to authenticated with check (public.is_allowed());
create policy "allow-list update" on public.parcels
  for update to authenticated using (public.is_allowed()) with check (public.is_allowed());
create policy "allow-list delete" on public.parcels
  for delete to authenticated using (public.is_allowed());

grant select, insert, update, delete on public.parcels to authenticated;
grant execute on function public.is_allowed() to authenticated;

-- ④ 自动更新修改时间 / Keep updated_at fresh
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
create trigger parcels_touch before update on public.parcels
  for each row execute function public.touch_updated_at();

-- ⑤ 实时同步 / Realtime (skip if it says the table is already a member)
alter publication supabase_realtime add table public.parcels;

-- ⑥ 把自己加进白名单 / Add yourself to the allow-list
-- insert into public.allowed_emails (email) values ('you@example.com');
