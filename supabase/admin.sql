-- 成员管理 / Member management
-- 给白名单加上「管理员」标记，并允许管理员在网页上查看、添加、移除成员。
-- Adds an admin flag to the allow-list and lets admins view / add / remove members from the web page.

alter table public.allowed_emails add column if not exists admin boolean not null default false;
alter table public.allowed_emails add column if not exists added_at timestamptz not null default now();

-- 当前登录的人是不是管理员？ / Is the signed-in user an admin?
create or replace function public.is_admin()
returns boolean
language sql stable security definer
set search_path = public
as $$
  select exists (
    select 1 from public.allowed_emails
    where lower(email) = lower(auth.jwt() ->> 'email') and admin
  );
$$;
grant execute on function public.is_admin() to authenticated;

-- 只有管理员能看名单、加人、删人；新加的人不能直接是管理员；管理员不能把自己删掉
-- Only admins can read / add / remove; new members can't be added as admins; admins can't remove themselves
create policy "admin can read members" on public.allowed_emails
  for select to authenticated using (public.is_admin());
create policy "admin can add members" on public.allowed_emails
  for insert to authenticated with check (public.is_admin() and admin = false);
create policy "admin can remove members" on public.allowed_emails
  for delete to authenticated
  using (public.is_admin() and lower(email) <> lower(auth.jwt() ->> 'email'));

grant select, insert, delete on public.allowed_emails to authenticated;
