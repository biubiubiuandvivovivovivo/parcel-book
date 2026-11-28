# Parcel Book · 包裹单号本

**English** | [简体中文](README.zh-CN.md)

A small web app for international students to keep track of parcels — courier deliveries, freight forwarding, and things friends carry home. It replaces the spreadsheet: one place for tracking numbers, pickup codes and pickup points, with a status for every parcel.

**Live site:** https://biubiubiuandvivovivovivo.github.io/parcel-book/ (sign-in required)

## Features

- **Three statuses**: *To pick up* · *In transit* · *Delivered*. Switch with one tap, filter by status, and see a count for each.
- **Pickup codes front and center**: for parcels waiting to be picked up, the pickup code is shown in large type with a copy button, ready at the locker.
- **Pickup point, carrier, person and notes** for every parcel. Supports parcels carried by friends, which have no tracking number.
- **Batch add**: write one parcel per line as `tracking number + item`, e.g. `73739348436524 Toast squishy`, and check the preview before saving.
- **Search** by tracking number, item, pickup code or pickup point.
- **Track a parcel** on 17TRACK with one tap.
- **Export to PDF**: an A4 list grouped by status, with page numbers.
- **Shared, in real time**: everyone on the allow-list sees changes from the others within seconds.
- **Email sign-in**: no passwords and no extra accounts. Enter your email and click the link you receive.

## How it works

| Part | What it does |
| --- | --- |
| `index.html` | The whole front end: one HTML file with plain JavaScript and no build step. Hosted on GitHub Pages. |
| Supabase | Postgres database, email magic-link sign-in, and realtime updates. |
| Row Level Security | Only signed-in users whose email is in `allowed_emails` can read or change parcels. Anyone else gets nothing, even with the public key. |
| `vendor/` | Local copies of supabase-js 2.119.0, html2canvas 1.4.1 and jsPDF 2.5.1, so the page doesn't depend on external CDNs. |

The Supabase URL and publishable key in `index.html` are meant to be public. The data is protected by the database policies in `supabase/schema.sql`, not by keeping the key secret. **Never** put the `service_role` / secret key in this repository.

## Set up your own copy

1. **Create a Supabase project** (the free plan is enough).
2. **Create the tables**: open *SQL Editor* in Supabase, paste [`supabase/schema.sql`](supabase/schema.sql), and run it.
3. **Add yourself to the allow-list**:
   ```sql
   insert into public.allowed_emails (email) values ('you@example.com');
   ```
4. **Point the page at your project**: in `index.html`, replace `SB_URL` and `SB_KEY` with your Project URL and publishable key.
5. **Publish**: push to GitHub, then go to *Settings → Pages* and deploy from the `main` branch, root folder.
6. **Set the sign-in redirect**: in Supabase, go to *Authentication → URL Configuration* and set the *Site URL* to your GitHub Pages address. Add the same address under *Redirect URLs*.

## Managing access

**From the web page (recommended).** Run [`supabase/admin.sql`](supabase/admin.sql) once, then mark yourself as admin:
```sql
update public.allowed_emails set admin = true where email = 'you@example.com';
```
Admins see a **Members** link next to *Sign out*, where they can list, add and remove members. Admins can't remove themselves, and members added from the page are never admins.

**With SQL.** Add a friend (already-listed emails are skipped):
```sql
insert into public.allowed_emails (email) values ('friend@example.com')
on conflict (email) do nothing;
```
Remove someone:
```sql
delete from public.allowed_emails where email = 'friend@example.com';
```

## Notes

- Supabase's built-in email service sends only a few sign-in emails per hour on the free plan. If people often can't sign in, connect your own SMTP service in the Supabase auth settings.
- Free Supabase projects may be paused after a long period with no activity. You can restore a paused project from the Supabase dashboard.
