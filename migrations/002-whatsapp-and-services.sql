-- Ronaq Deals + Ronaq Digital - migration 002
-- Run AFTER the base schema (~/workspace/your_files/schema.txt) in the Supabase
-- Dashboard > SQL Editor > New query > Paste > Run.
-- Every statement uses IF NOT EXISTS / IF NOT EXISTS-style guards, so running
-- this file again is safe: it will not delete anything and will not create
-- duplicates.
--
-- What it adds:
--   1. products.whatsapp_enabled - the admin panel's "WhatsApp button: Yes / No"
--      toggle. TRUE = the product shows a WhatsApp order button on the public
--      store; FALSE = no WhatsApp button for that product. Defaults to TRUE.
--   2. products.old_price - the strikethrough "old" price shown on the live
--      store (NULL for the 19 abaya/hijab products, which have no old price).
--   3. products.tag - the badge shown on the product card: best / deal /
--      featured / new / special (empty = no badge).
--   4. services table - the 14 Ronaq Digital services (no prices on the store;
--      details and price are confirmed on WhatsApp only).

ALTER TABLE products ADD COLUMN IF NOT EXISTS whatsapp_enabled BOOLEAN NOT NULL DEFAULT TRUE;
ALTER TABLE products ADD COLUMN IF NOT EXISTS old_price INTEGER CHECK (old_price >= 0);
ALTER TABLE products ADD COLUMN IF NOT EXISTS tag TEXT NOT NULL DEFAULT '';

CREATE TABLE IF NOT EXISTS services (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  urdu TEXT NOT NULL DEFAULT '',
  category TEXT NOT NULL DEFAULT 'extra',
  icon TEXT NOT NULL DEFAULT '',
  includes TEXT[] NOT NULL DEFAULT '{}',
  best TEXT NOT NULL DEFAULT '',
  whatsapp_enabled BOOLEAN NOT NULL DEFAULT TRUE,
  active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_services_category ON services (category);
CREATE INDEX IF NOT EXISTS idx_services_active ON services (active);
