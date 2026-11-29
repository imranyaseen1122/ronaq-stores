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
   - `migrations/003-session-table.sql` (creates the `session` table that
     stores admin logins in Postgres, so they survive across Vercel
     serverless invocations)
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

## 3b. Deploy on Vercel (alternative — Hobby free plan, no card)

The same code also deploys on Vercel serverless. Each service is its own
Vercel project; the entry point is `api/index.js` (the Express app from
`app.js`) and `vercel.json` routes every request to it. `npm start`
(`server.js`) is untouched and keeps working on Render / Koyeb / local Node.

1. On https://vercel.com sign up (GitHub is easiest) — Hobby plan, free,
   no card.
2. **Import** the repo, then create **two projects**, one per service:
   - Project 1: Root Directory `deals` (import the `ronaq-deals-server`
     repo, or the `deals/` folder of the combined repo).
   - Project 2: Root Directory `digital`.
   - Framework preset: **Other** (plain Node.js). Build Command:
     `npm install`. Output: leave empty.
3. In each project's **Settings → Environment Variables**, add the same
   four variables from section 2 (`DATABASE_URL`, `SESSION_SECRET`,
   `ADMIN_EMAIL`, `ADMIN_PASSWORD`). Use the **session pooler** connection
   string from Supabase for `DATABASE_URL` if the direct connection is
   IPv6-only (Supabase → Database → Connection string → session pooler).
4. Deploy. Each project gets a `https://<name>.vercel.app` URL.

**Vercel differences to know:**
- **First admin:** `server.js` never runs on Vercel, so the admin is NOT
  auto-created from env vars on startup. Open `/admin` after deploy and
  use the **Create Admin Account** form once (same email + password).
- **Seeding:** there is no server shell on Vercel, so `npm run seed`
  cannot be run there. Log in to `/admin` → **Settings** tab → **Seed
  data** button (see section 4, option C).
- **Sessions:** admin logins are stored in the `session` table in
  Postgres (migration 003), so a login survives across serverless
  invocations. Make sure migration 003 was run in Supabase (section 1).
- **Hobby limits:** serverless functions are capped at 300 seconds per
  invocation on Hobby (Fluid compute, Vercel's current default — limits
  change, so check Vercel's docs if it ever matters). The first request
  after idle can be slow (cold start). The store's requests are quick
  database reads, well inside the limit. Uploads are not supported (the
  app has none).

## 4. Seed the data (once, after the database is up)

From each service folder, with `DATABASE_URL` set in your shell:

```bash
cd deals   && npm install && npm run seed   # 76 products
cd digital && npm install && npm run seed   # 14 services
```

The seeds upsert by name, so they are safe to run again — they will not
duplicate anything. If the products/services tables are empty after deploy,
run the seeds from your own machine (or from Render's Shell tab).

**C) From the admin panel (works on Vercel, where there is no shell):**
log in to `/admin` → **Settings** tab → **Seed data** button (with a
confirmation). It runs the same seed and shows the counts (76 products /
14 services). It needs a logged-in admin — it never runs for visitors.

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

## 7b. Vercel support — verified 2026-11-29 (second test run)

The Vercel adaptation (Postgres sessions + `api/index.js` + `vercel.json` +
admin seed endpoint) was verified the same way, against a fresh in-memory
Postgres (pg-mem) with real HTTP calls: **52/54 checks passed** (harness
kept at `/tmp/vercel-verify/verify.js` — ephemeral, not part of the
deploy). The throwaway test admin was passed only as an inline shell env
var and never written to any file.

Verified:
- `node --check` passes on every changed `.js` file in both services
  (app.js, db/seed.js, api/index.js, public/js/admin.js).
- `npm install` completes in both services with the new
  `connect-pg-simple` dependency.
- Schema + migration 002 + migration 003 (session table) run cleanly.
- **Two-instance session test (the Vercel proof):** admin logs in on
  instance A of each service, then the session cookie from A is used for
  an admin request on a second, separate instance B — it succeeds (200),
  while the same request without a cookie is 401. Sessions really live in
  Postgres now, so a login survives across serverless invocations.
- Admin seed endpoint: 401 without login; logged in it returns
  `{ products: 76 }` / `{ services: 14 }`, and re-running it keeps the
  counts at 76 / 14 (idempotent upsert, same as `npm run seed`).
- Full admin flow again with the new session store: setup, wrong password
  → 401, TOTP QR setup + enable with a real code, logout, login with 2FA
  → `need_totp` → verify. The same shared admin login works on Digital.
- Admin CRUD with the WhatsApp toggle on both services; public settings
  never contain an email address; `api/index.js` serves the storefronts
  (76 products / 14 services) exactly like `app.js`.
- `npm start` still boots **without** a `DATABASE_URL`: `/` and `/admin`
  serve 200, `/api/products` / `/api/services` return the honest 503
  "Database is not set up yet" — verified by actually running both
  servers locally with no database.
- Credential sweep: no `.env` file, no `DATABASE_URL`, `SESSION_SECRET`
  or `ADMIN_PASSWORD` value anywhere in the repo.

**Not verified locally (same pg-mem limits as the first run):**
- **POST /api/orders** still cannot complete in pg-mem: `id =
  ANY($1::int[])` returns zero rows (re-confirmed via the pg adapter this
  time). The endpoint's validation was exercised (malformed payload →
  400). **Re-verify order creation against the real Supabase project
  after deploy.** Order-track field values were not re-checked for the
  same reason (no order could be created in the harness).
- **Migration 003 verbatim** cannot run in pg-mem (it cannot parse
  `COLLATE "default"`). The harness used an equivalent table
  (`sess text`, `expire timestamp` without precision) because pg-mem also
  cannot insert a JS object into a `json` column and cannot compare
  `timestamp(6)` with plain `timestamp`. The real migration 003 is
  standard Postgres (the same DDL connect-pg-simple itself ships) and
  runs verbatim on Supabase — **run it there and confirm the `session`
  table exists.**
- **Not verified yet (needs a real Vercel deploy):** the actual Vercel
  deployment — import, env vars, cold start, and the first-admin setup
  form on `/admin` (server.js never runs on Vercel, so the admin is
  created from the setup form, not from env vars).

## Speed notes (2026-11-30)
- Functions run in `bom1` (Mumbai, `vercel.json` regions) — next to the Supabase
  DB in ap-south-1, so the catalogue API is not slowed by a US-to-Mumbai hop.
- Public catalogue APIs (`/api/products`, `/api/services`, single-item, reviews,
  `/api/public-settings`) send `Cache-Control: public, max-age=0, s-maxage=60,
  stale-while-revalidate=300` — the edge serves repeat visits, new items appear
  within ~60s. Never cache admin / checkout / per-order endpoints.
- `index.html`, `cart.html`, `admin.html` are ALSO copied into `public/` so the
  edge serves the page shell statically. The root copies stay as the Express
  fallback — when you edit a page, update BOTH copies and redeploy.
- Logos in `public/images/logo.png` are 512px palette PNGs (~34KB).
