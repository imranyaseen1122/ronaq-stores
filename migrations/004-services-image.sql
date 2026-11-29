-- Add an image column to services so the admin can attach a photo to a service.
-- Run in the Supabase SQL Editor on project "ronaq-stores" (after base schema
-- and migration 002). Safe to re-run: IF NOT EXISTS.
ALTER TABLE services ADD COLUMN IF NOT EXISTS image TEXT NOT NULL DEFAULT '';
