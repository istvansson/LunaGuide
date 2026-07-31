-- Run once on a fresh database. Idempotent (IF NOT EXISTS), so safe to re-run.
-- index.js runs this automatically on boot when DATABASE_URL is set.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ── Devices ──────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS devices (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id   TEXT UNIQUE NOT NULL,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ── Partner pairs ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS partner_pairs (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pair_id      TEXT UNIQUE NOT NULL,
    invite_code  TEXT UNIQUE NOT NULL,
    device_id_1  TEXT NOT NULL,
    device_id_2  TEXT,
    created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ── Partner snapshots ─────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS partner_snapshots (
    pair_id           TEXT PRIMARY KEY,
    phase             TEXT,
    phase_emoji       TEXT,
    energy_level      TEXT,
    partner_tip       TEXT,
    phase_description TEXT,
    updated_at        TIMESTAMPTZ DEFAULT NOW()
);

-- ── Grocery items ─────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS grocery_items (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pair_id     TEXT NOT NULL,
    name        TEXT NOT NULL,
    added_by    TEXT NOT NULL,
    is_checked  BOOLEAN DEFAULT FALSE,
    created_at  TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_grocery_pair ON grocery_items (pair_id, created_at ASC);

-- ── Partner phones ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS partner_phones (
    pair_id    TEXT PRIMARY KEY,
    phone      TEXT,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- ── Referrals ─────────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS referrals (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code             TEXT UNIQUE NOT NULL,
    owner_device_id  TEXT NOT NULL,
    total_uses       INT DEFAULT 0,
    reward_days      INT DEFAULT 0,
    created_at       TIMESTAMPTZ DEFAULT NOW()
);

-- ── Referral redemptions (one redemption per device per code) ─────────────────
CREATE TABLE IF NOT EXISTS referral_redemptions (
    code                TEXT NOT NULL,
    redeemer_device_id  TEXT NOT NULL,
    created_at          TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (code, redeemer_device_id)
);

-- ── Subscription cache (App Store Server Notifications) ───────────────────────
CREATE TABLE IF NOT EXISTS subscriptions (
    device_id          TEXT PRIMARY KEY,
    product_id         TEXT,
    status             TEXT,       -- active | expired | cancelled
    expires_at         TIMESTAMPTZ,
    updated_at         TIMESTAMPTZ DEFAULT NOW()
);

-- ── Community contributions ────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS community_contributions (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id    TEXT NOT NULL,
    phase        TEXT NOT NULL,
    cycle_bucket INT  NOT NULL,    -- bucketed cycle length: 21 | 25 | 28 | 32 | 35
    categories   TEXT[] NOT NULL DEFAULT '{}',
    note         TEXT,
    created_at   TIMESTAMPTZ DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_community_phase_bucket
    ON community_contributions (phase, cycle_bucket, created_at DESC);
