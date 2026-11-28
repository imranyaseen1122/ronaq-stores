# Ronaq Stores — Server (Admin) Versions — Deploy README

Two server versions, ready to deploy once the Supabase project exists:

- **`deals/`** — Ronaq Deals (76 products, luxury navy/gold storefront, admin panel)
- **`digital/`** — Ronaq Digital (14 services, no prices, admin panel)

**Nothing here is deployed yet. Nothing in this folder calls Supabase or
Render. Do not deploy until the Supabase project "ronaq-stores" is created.**

## 1. Supabase (one project, shared by both stores)

1. Create a free-tier project named **ronaq-stores** (region Mumbai, else
   Singapore). No card is needed.
2. In the Supabase Dashboard, open the **SQL Editor** and run, in this order:
   - `~/workspace/your_files/schema.txt` (the base schema — creates
     `admin_users`, `products`, `orders`, `order_items`, `settings`, etc.)
   - `migrations/002-whatsapp-and-services.sql` (adds `products.whatsapp_enabled`,
     `products.old_price`, `products.tag`, and the `services` table for Ronaq Digital)
3. Copy the **Project URL** and project reference ID. You will need them for
   the `DATABASE_URL` below (Dashboard → Project Settings → Database →
   Connection string, URI).

## 2. Environment variables (Render — same values for BOTH services)

| Variable | What it is | Where it comes from |
|---|---|---|
| `DATABASE_URL` | Supabase Postgres connection string | Supabase → Project Settings → Database → Connection string (URI). Replace `[YOUR-PASSWORD]` with the database password chosen when the project was created. **Same value for both services — one shared database.** |
| `SESSION_SECRET` | A long random string that keeps admin logins safe | Render can generate it (`generateValue` in render.yaml) or paste your own long random text. **Same value on both services is fine.** |
| `ADMIN_EMAIL` | The admin login name (an email address) | **Set it by hand in the Render dashboard.** This is the login email for the admin panel of BOTH stores. It is never shown anywhere on any store page. |
| `ADMIN_PASSWORD` | The admin login password (at least 8 characters) | **Set it by hand in the Render dashboard.** On first startup, if no admin exists, the server bcrypt-hashes this password into `admin_users` and never stores the plain text. |

**The Supabase account email and the admin login email are separate things.**
The Supabase account is the account used to create the project (e.g. the
email the Supabase signup was made with). The admin login email is the email
the store owner types on the `/admin` page to log into his stores. They do
not have to match.

**No real values are in this folder.** `render.yaml` in each service marks
`DATABASE_URL`, `ADMIN_EMAIL` and `ADMIN_PASSWORD` as `sync: false` — they
must be entered in the Render dashboard (Environment tab) for each service.
`SESSION_SECRET` uses `generateValue: true`. Never commit a `.env` file.
Never share `DATABASE_URL`, `ADMIN_EMAIL` or `ADMIN_PASSWORD` with anyone —
not even in chat with an AI assistant.

## 3. Deploy on Render

Two web services (one per folder). Either:

- **Blueprint:** push this folder to a Git repo and deploy from each
  `render.yaml` (each file deploys its own service), or
- **Manual:** Render Dashboard → New → Web Service → pick the repo and set
  the **Root Directory** to `deals` (or `digital`), then enter the settings
  below.

Per service:

| Setting | Deals | Digital |
|---|---|---|
| Root Directory | `deals` | `digital` |
| Environment | Node | Node |
| Plan | Free | Free |
| Build Command | `npm install` | `npm install` |
| Start Command | `npm start` | `npm start` |

After the first deploy, set the four env vars above in each service's
Environment tab, then redeploy (or restart) so the server creates the admin
account from `ADMIN_EMAIL` / `ADMIN_PASSWORD` on startup.

## 4. Seed the data (once, after the database is up)

From each service folder, with `DATABASE_URL` set in your shell:

```bash
cd deals   && npm install && npm run seed   # 76 products
cd digital && npm install && npm run seed   # 14 services
```

The seeds upsert by name, so they are safe to run again — they will not
duplicate anything. If the products/services tables are empty after deploy,
run the seeds from your own machine (or from Render's Shell tab).

## 5. Log in to the admin panel

1. Open `https://<your-render-url>/admin` for either store.
2. Log in with the `ADMIN_EMAIL` + `ADMIN_PASSWORD` you set in Render.
   (If no admin exists, the page first shows "Create Admin Account" — use
   the same email + password.)
3. Optional but recommended: scan the QR code with an authenticator app
   (Google / Microsoft Authenticator) and turn on 2FA. There is a
   "Skip for now" button — the login still works without it, and the QR
   setup is offered again on the next login.
4. Deals admin: Products tab (add / edit / delete, with a **WhatsApp button
   Yes / No** toggle on every form, default Yes) and Settings tab.
   Digital admin: Services tab (same WhatsApp toggle) and Settings tab
   (JazzCash / Easypaisa payment instructions).
5. Changes save to Postgres and show on the public store immediately.

## 6. Notes and honest limits

- **Public storefronts never show the admin email.** There is no hardcoded
  email anywhere in the code, and `/api/admin/status` never returns it.
- **No "forgot password" button.** If the admin password is lost, someone
  with Supabase access must delete the row from `admin_users` (SQL Editor:
  `DELETE FROM admin_users;`), then the server will create a fresh admin
  from the `ADMIN_EMAIL` / `ADMIN_PASSWORD` env vars on the next restart —
  or the setup page can create it again.
- **WhatsApp order links are plain** `https://wa.me/923372856143` — no
  prefilled text. On Deals, the order summary travels by the customer
  copying it and pasting it in WhatsApp. On Digital, the same applies to
  the My List summary.
- **Ronaq Digital has no prices and no COD.** Details and price are
  confirmed on WhatsApp only; payment is advance JazzCash / Easypaisa, and
  the payment number is shared on WhatsApp (never printed on the page).
- **No fake reviews anywhere.** The Deals storefront shows review counts
  only from real, approved reviews in the database; Digital shows no review
  numbers at all.
- **The static Netlify copies are separate.** These server versions are new
  deployments (Render URLs). The Netlify sites (`ronaq-deals.netlify.app`,
  `ronaq-digital.netlify.app`) and the muse.ai links are not changed by this
  work and keep working as they are.
- **Free Render plan sleeps.** On Render's free plan a service spins down
  after inactivity and takes ~a minute to wake on the first visit. That is
  normal for the free plan.

## 7. What was verified locally (before any deploy)

Full end-to-end test run on 2026-11-29 against an **in-memory Postgres
(pg-mem)** with real HTTP calls to both servers: **39/39 checks passed**
(test harness kept at `/tmp/ronaq-test/test.js` — ephemeral, not part of the
deploy). The throwaway admin used for the test was passed only as an inline
shell env var and was never written to any file.

Verified:
- `node --check` passes on every `.js` file in both services (app.js,
  server.js, db/seed.js, public/js/store.js, public/js/admin.js).
- `npm install` completes in both services (Node v24.22.1).
- Both servers boot **without** a `DATABASE_URL` set: `/` and `/admin`
  serve their pages (200), and `/api/products` / `/api/services` return
  `503 "Database is not set up yet"`. This is the expected behaviour until
  Supabase exists — it proves the boot path works.
- Base schema + migration 002 run cleanly.
- Seeds: **76 products** and **14 services** land in the database
  (Earbuds Rs 923 verified; services have no price field).
- Full admin flow on Deals: setup creates the admin (wrong password → 401,
  second setup → 403), TOTP QR setup + enable with a real authenticator
  code, logout, login with 2FA on → `need_totp`, TOTP verify → logged in.
  **The same shared admin login works on Digital** (login → need_totp →
  verify) — proving both services share one `admin_users` table.
- Admin CRUD with the WhatsApp toggle: create product/service with
  WhatsApp **No** → public list shows `whatsapp_enabled: false`; edit to
  **Yes** → flag flips; delete → counts return to 76 / 14.
- `ensureAdminFromEnv()` returns `already-exists` when an admin is present.
- Public settings endpoints return payment instructions and **never contain
  an email address**.
- Digital settings round-trip (save JazzCash note → visible publicly).
- Order track endpoint: returns 200 + order object on matching number +
  phone, 404 on wrong phone.

**Not fully verified locally (pg-mem limits, not app bugs):**
- **POST /api/orders (order creation)** could not complete in the harness:
  pg-mem returns zero rows for `id = ANY($1::int[])` (proven by direct
  test — `id = $1` returns the row fine). That query is standard Postgres
  and works on Supabase. The endpoint's validation was exercised (it
  rejected a malformed payload with 400). **Re-verify order creation
  against the real Supabase project after deploy.**
- **Order-track values**: pg-mem returns NULL for non-aggregated columns
  under `GROUP BY o.id` (real Postgres resolves them via the primary-key
  functional dependency). The endpoint's match/no-match behaviour was
  verified; the actual field values must be re-checked on Supabase.
- **Not verified yet (needs the real Supabase project):** the full flow
  against Supabase — schema + migration 002 run, seed into Supabase,
  admin created from env vars on Render, and the public store reading live
  products/services from Postgres. That is the first thing to check after
  the Supabase project is created.
