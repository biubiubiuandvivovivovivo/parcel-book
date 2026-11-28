# 包裹单号本 · Parcel Book

[English](README.md) | **简体中文**

一个给留学生用的包裹整理小工具，适合快递、转运、托朋友带东西这几种情况。它代替原来的 Excel 表格，把单号、取件码、取件点集中放在一个地方，每个包裹都标着当前状态。

**网址：** https://biubiubiuandvivovivovivo.github.io/parcel-book/ （需要登录）

## 功能

- **三种状态**：待取、运输中、已签收。一键切换，可以按状态筛选，每种状态有多少件一目了然。
- **取件码放大显示**：待取的包裹，取件码会用大号字显示，旁边有复制按钮，到了快递柜前一眼就能看到。
- **信息齐全**：每个包裹都能记驿站 / 取件点、快递公司、相关的人和备注。朋友代带的东西没有单号也能记。
- **批量添加**：每行写「单号 + 物品」，比如 `73739348436524 吐司条捏捏`，一次可以写很多行，保存前可以先看预览。
- **搜索**：可以按单号、物品、取件码、驿站搜。
- **查物流**：一键跳到 17TRACK 查实时物流。
- **导出 PDF**：A4 大小，按状态分组，带页码。
- **多人实时同步**：白名单里的人改了什么，其他人几秒内就能看到。
- **邮箱登录**：不用密码，也不用注册别的账号。输入邮箱，点一下收到的链接就能进来。

## 它是怎么工作的

| 部分 | 作用 |
| --- | --- |
| `index.html` | 整个前端就这一个 HTML 文件，用的是原生 JavaScript，不需要构建。放在 GitHub Pages 上。 |
| Supabase | 提供 Postgres 数据库、邮箱链接登录和实时推送。 |
| 行级安全（RLS） | 只有已经登录、并且邮箱在 `allowed_emails` 白名单里的人，才能读取和修改包裹。其他人就算拿到公开钥匙，也什么都读不到。 |
| `vendor/` | supabase-js 2.119.0、html2canvas 1.4.1、jsPDF 2.5.1 的本地副本，不依赖外部 CDN，在国内打开也不会因为某个外部网站加载不了而卡住。 |

`index.html` 里的 Supabase 地址和 publishable key 本来就是公开的。保护数据的是 `supabase/schema.sql` 里的数据库规则，不是靠把钥匙藏起来。**千万不要**把 `service_role`（也叫 secret）key 放进这个仓库。

## 自己搭一份

1. **新建 Supabase 项目**，免费版就够用。
2. **建表**：在 Supabase 打开 *SQL Editor*，粘贴 [`supabase/schema.sql`](supabase/schema.sql) 的内容，然后运行。
3. **把自己加进白名单**：
   ```sql
   insert into public.allowed_emails (email) values ('you@example.com');
   ```
4. **连上你的项目**：把 `index.html` 里的 `SB_URL` 和 `SB_KEY` 换成你自己的 Project URL 和 publishable key。
5. **发布**：推送到 GitHub，在仓库的 *Settings → Pages* 里选择从 `main` 分支的根目录发布。
6. **设置登录跳转地址**：在 Supabase 的 *Authentication → URL Configuration* 里，把 *Site URL* 设成你的 GitHub Pages 网址，*Redirect URLs* 里也加上同一个网址。

## 管理谁能用

**在网页上管理（推荐）。** 先运行一次 [`supabase/admin.sql`](supabase/admin.sql)，再把自己设为管理员：
```sql
update public.allowed_emails set admin = true where email = 'you@example.com';
```
管理员登录后，「退出登录」旁边会多一个「成员管理」，可以在那里查看名单、添加和移除成员。管理员不能把自己移除；从网页上加进来的人不会是管理员。

**用 SQL 管理。** 加一个朋友（已经在名单里的会自动跳过）：
```sql
insert into public.allowed_emails (email) values ('friend@example.com')
on conflict (email) do nothing;
```
移除一个人：
```sql
delete from public.allowed_emails where email = 'friend@example.com';
```

## 注意事项

- Supabase 免费版自带的邮件服务，每小时只能发几封登录邮件。如果经常有人收不到登录邮件，可以在 Supabase 的登录设置里接入你自己的邮件服务（SMTP）。
- 免费版项目如果长时间没人用，可能会被暂停。在 Supabase 控制台里可以恢复。
