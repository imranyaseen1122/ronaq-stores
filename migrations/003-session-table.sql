-- Session table for the Postgres session store (connect-pg-simple).
-- Run once in the Supabase SQL Editor, after the base schema and
-- migrations/002-whatsapp-and-services.sql. Safe to run again.
--
-- Admin logins are stored here so they survive across Vercel serverless
-- invocations (in-memory sessions would be lost between requests, because
-- each request may run in a fresh instance). The same table is used on
-- Render / Koyeb / local Node hosts - the session store is the same code
-- everywhere, only the hosting changes.
CREATE TABLE IF NOT EXISTS "session" (
  "sid" varchar NOT NULL COLLATE "default",
  "sess" json NOT NULL,
  "expire" timestamp(6) NOT NULL,
  CONSTRAINT "session_pkey" PRIMARY KEY ("sid")
);

CREATE INDEX IF NOT EXISTS "IDX_session_expire" ON "session" ("expire");
