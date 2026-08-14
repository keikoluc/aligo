const { Pool } = require('pg');

const pool = new Pool({ connectionString: process.env.DATABASE_URL });

const SCHEMA = `
  CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    avatar_url TEXT,
    auth_provider TEXT NOT NULL,
    is_verified INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  CREATE TABLE IF NOT EXISTS otp_codes (
    id SERIAL PRIMARY KEY,
    email TEXT NOT NULL,
    code_hash TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    consumed INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  CREATE INDEX IF NOT EXISTS idx_otp_email ON otp_codes(email);

  ALTER TABLE users ADD COLUMN IF NOT EXISTS role TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS phone TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS address TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS age INTEGER;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS lat DOUBLE PRECISION;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS lng DOUBLE PRECISION;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS fcm_token TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS telegram_chat_id TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS telegram_link_code TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS telegram_link_code_expires_at TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS telegram_language TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS is_blocked INTEGER NOT NULL DEFAULT 0;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS is_available INTEGER NOT NULL DEFAULT 0;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS available_dropoff_label TEXT;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS available_dropoff_lat DOUBLE PRECISION;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS available_dropoff_lng DOUBLE PRECISION;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS available_departs_at TIMESTAMPTZ;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS availability_updated_at TIMESTAMPTZ;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS notifications_last_read_at TIMESTAMPTZ;
  ALTER TABLE users ADD COLUMN IF NOT EXISTS support_last_read_at TIMESTAMPTZ;

  -- Phone+password is now the normal login method (see routes/auth.js);
  -- email OTP is verification/recovery only. password_hash is nullable —
  -- an account created before this (or via Google, which never needed
  -- one) simply hasn't set one yet; forgot-password is also how such an
  -- account sets its first one, not just how it recovers a lost one.
  ALTER TABLE users ADD COLUMN IF NOT EXISTS password_hash TEXT;
  -- One-time backfill so the unique index below doesn't collide on old
  -- rows that stored "no phone yet" as '' instead of NULL.
  UPDATE users SET phone = NULL WHERE phone = '';
  -- Partial unique index (NULLs excluded) — phone is the login
  -- identifier now, so it must be unique, but plenty of existing/legacy
  -- rows still have no phone on file at all.
  CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone) WHERE phone IS NOT NULL;

  CREATE TABLE IF NOT EXISTS driver_vehicles (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id),
    brand_model TEXT,
    color TEXT,
    plate_number TEXT,
    size_label TEXT,
    has_refrigeration INTEGER NOT NULL DEFAULT 0,
    has_side_rear_tent INTEGER NOT NULL DEFAULT 0,
    has_lift INTEGER NOT NULL DEFAULT 0,
    has_tie_down_straps INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  ALTER TABLE driver_vehicles ADD COLUMN IF NOT EXISTS capacity_tons DOUBLE PRECISION;

  CREATE TABLE IF NOT EXISTS cargo_listings (
    id SERIAL PRIMARY KEY,
    shipper_id INTEGER NOT NULL REFERENCES users(id),
    cargo_type TEXT NOT NULL,
    description TEXT,
    pickup_label TEXT NOT NULL,
    pickup_lat DOUBLE PRECISION NOT NULL,
    pickup_lng DOUBLE PRECISION NOT NULL,
    dropoff_label TEXT NOT NULL,
    dropoff_lat DOUBLE PRECISION NOT NULL,
    dropoff_lng DOUBLE PRECISION NOT NULL,
    price DOUBLE PRECISION NOT NULL,
    weight_tons DOUBLE PRECISION,
    route_distance_km DOUBLE PRECISION,
    route_duration_min DOUBLE PRECISION,
    contact_phone TEXT,
    contact_phone_2 TEXT,
    status TEXT NOT NULL DEFAULT 'open',
    driver_id INTEGER REFERENCES users(id),
    driver_lat DOUBLE PRECISION,
    driver_lng DOUBLE PRECISION,
    driver_location_updated_at TIMESTAMPTZ,
    requires_refrigeration INTEGER NOT NULL DEFAULT 0,
    requires_side_rear_tent INTEGER NOT NULL DEFAULT 0,
    requires_lift INTEGER NOT NULL DEFAULT 0,
    requires_tie_down_straps INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    completed_at TIMESTAMPTZ
  );

  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS driver_lat DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS driver_lng DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS driver_location_updated_at TIMESTAMPTZ;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS requires_refrigeration INTEGER NOT NULL DEFAULT 0;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS requires_side_rear_tent INTEGER NOT NULL DEFAULT 0;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS requires_lift INTEGER NOT NULL DEFAULT 0;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS requires_tie_down_straps INTEGER NOT NULL DEFAULT 0;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS weight_tons DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS pickup_deadline TIMESTAMPTZ;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS route_distance_km DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS route_duration_min DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS contact_phone TEXT;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS contact_phone_2 TEXT;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS completed_at TIMESTAMPTZ;

  -- Auto-dispatch: 'manual' (default, today's behavior) vs 'auto' (ALIGO
  -- ranks eligible drivers and sends sequential/batched offers on its own).
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS dispatch_mode TEXT NOT NULL DEFAULT 'manual';
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS dispatch_status TEXT NOT NULL DEFAULT 'idle';
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS max_price DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS min_driver_rating DOUBLE PRECISION;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS preferred_driver_ids TEXT;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS excluded_driver_ids TEXT;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS auto_assign INTEGER NOT NULL DEFAULT 1;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS dispatch_batch_size INTEGER NOT NULL DEFAULT 1;
  ALTER TABLE cargo_listings ADD COLUMN IF NOT EXISTS offer_ttl_seconds INTEGER NOT NULL DEFAULT 300;

  CREATE INDEX IF NOT EXISTS idx_cargo_status ON cargo_listings(status);
  CREATE INDEX IF NOT EXISTS idx_cargo_dispatch ON cargo_listings(dispatch_mode, dispatch_status, status);

  CREATE TABLE IF NOT EXISTS ratings (
    id SERIAL PRIMARY KEY,
    listing_id INTEGER NOT NULL REFERENCES cargo_listings(id),
    rater_id INTEGER NOT NULL REFERENCES users(id),
    ratee_id INTEGER NOT NULL REFERENCES users(id),
    stars INTEGER NOT NULL,
    comment TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(listing_id, rater_id)
  );

  CREATE INDEX IF NOT EXISTS idx_ratings_ratee ON ratings(ratee_id);

  CREATE TABLE IF NOT EXISTS support_messages (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    role TEXT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  CREATE INDEX IF NOT EXISTS idx_support_messages_user ON support_messages(user_id);

  CREATE TABLE IF NOT EXISTS notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id),
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    body TEXT,
    data TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);

  -- Dispatch-behavior preferences a driver sets separately from their
  -- vehicle capability data (driver_vehicles) — what they *want*, not
  -- what their truck *is*. 1:1 with users, created lazily on first save.
  CREATE TABLE IF NOT EXISTS driver_preferences (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id),
    auto_offers_enabled INTEGER NOT NULL DEFAULT 1,
    min_price DOUBLE PRECISION,
    max_distance_km DOUBLE PRECISION,
    preferred_regions TEXT,
    preferred_cargo_types TEXT,
    working_hours_start TEXT,
    working_hours_end TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
  );

  -- One row per candidate ALIGO considered for a listing's auto-dispatch —
  -- doubles as the full dispatch history/audit trail (ordered by
  -- listing_id, round, sent_at), no separate history table needed.
  CREATE TABLE IF NOT EXISTS offers (
    id SERIAL PRIMARY KEY,
    listing_id INTEGER NOT NULL REFERENCES cargo_listings(id),
    driver_id INTEGER NOT NULL REFERENCES users(id),
    match_score DOUBLE PRECISION NOT NULL,
    match_breakdown TEXT,
    round INTEGER NOT NULL DEFAULT 1,
    status TEXT NOT NULL DEFAULT 'pending',
    sent_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL,
    responded_at TIMESTAMPTZ
  );

  CREATE INDEX IF NOT EXISTS idx_offers_pending_expiry ON offers(status, expires_at);
  CREATE INDEX IF NOT EXISTS idx_offers_driver_pending ON offers(driver_id, status);
  CREATE INDEX IF NOT EXISTS idx_offers_listing ON offers(listing_id);
`;

const ready = pool.query(SCHEMA).catch((err) => {
  console.error('Failed to initialize Postgres schema:', err.message);
  process.exit(1);
});

/** Converts sqlite-style `?` placeholders to Postgres `$1, $2, ...`. */
function toPositional(sql) {
  let i = 0;
  return sql.replace(/\?/g, () => `$${++i}`);
}

async function get(sql, params = []) {
  await ready;
  const result = await pool.query(toPositional(sql), params);
  return result.rows[0];
}

async function all(sql, params = []) {
  await ready;
  const result = await pool.query(toPositional(sql), params);
  return result.rows;
}

async function run(sql, params = []) {
  await ready;
  const isInsert = /^\s*INSERT INTO/i.test(sql) && !/RETURNING/i.test(sql);
  const finalSql = isInsert ? `${sql} RETURNING id` : sql;
  const result = await pool.query(toPositional(finalSql), params);
  return {
    lastInsertRowid: isInsert ? result.rows[0]?.id : undefined,
    changes: result.rowCount,
  };
}

module.exports = { get, all, run };
