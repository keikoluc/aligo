const path = require('path');
const Database = require('better-sqlite3');

// Tests set SQLITE_PATH=:memory: so they get a fresh, isolated database
// instead of touching the real dev data in aligo.sqlite.
const dbPath =
  process.env.SQLITE_PATH || path.join(__dirname, '..', '..', 'aligo.sqlite');
const db = new Database(dbPath);

// WAL mode isn't supported for in-memory databases (used in tests).
if (dbPath !== ':memory:') {
  db.pragma('journal_mode = WAL');
}

db.exec(`
  CREATE TABLE IF NOT EXISTS users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT UNIQUE NOT NULL,
    full_name TEXT,
    avatar_url TEXT,
    auth_provider TEXT NOT NULL,
    is_verified INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE TABLE IF NOT EXISTS otp_codes (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    email TEXT NOT NULL,
    code_hash TEXT NOT NULL,
    expires_at TEXT NOT NULL,
    consumed INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_otp_email ON otp_codes(email);

  CREATE TABLE IF NOT EXISTS driver_vehicles (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id),
    brand_model TEXT,
    color TEXT,
    plate_number TEXT,
    size_label TEXT,
    has_refrigeration INTEGER NOT NULL DEFAULT 0,
    has_side_rear_tent INTEGER NOT NULL DEFAULT 0,
    has_lift INTEGER NOT NULL DEFAULT 0,
    has_tie_down_straps INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE TABLE IF NOT EXISTS cargo_listings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    shipper_id INTEGER NOT NULL REFERENCES users(id),
    cargo_type TEXT NOT NULL,
    description TEXT,
    pickup_label TEXT NOT NULL,
    pickup_lat REAL NOT NULL,
    pickup_lng REAL NOT NULL,
    dropoff_label TEXT NOT NULL,
    dropoff_lat REAL NOT NULL,
    dropoff_lng REAL NOT NULL,
    price REAL NOT NULL,
    weight_tons REAL,
    route_distance_km REAL,
    route_duration_min REAL,
    contact_phone TEXT,
    contact_phone_2 TEXT,
    status TEXT NOT NULL DEFAULT 'open',
    driver_id INTEGER REFERENCES users(id),
    driver_lat REAL,
    driver_lng REAL,
    driver_location_updated_at TEXT,
    requires_refrigeration INTEGER NOT NULL DEFAULT 0,
    requires_side_rear_tent INTEGER NOT NULL DEFAULT 0,
    requires_lift INTEGER NOT NULL DEFAULT 0,
    requires_tie_down_straps INTEGER NOT NULL DEFAULT 0,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    completed_at TEXT
  );

  CREATE INDEX IF NOT EXISTS idx_cargo_status ON cargo_listings(status);

  CREATE TABLE IF NOT EXISTS ratings (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    listing_id INTEGER NOT NULL REFERENCES cargo_listings(id),
    rater_id INTEGER NOT NULL REFERENCES users(id),
    ratee_id INTEGER NOT NULL REFERENCES users(id),
    stars INTEGER NOT NULL,
    comment TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    UNIQUE(listing_id, rater_id)
  );

  CREATE INDEX IF NOT EXISTS idx_ratings_ratee ON ratings(ratee_id);

  CREATE TABLE IF NOT EXISTS support_messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id),
    role TEXT NOT NULL,
    content TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_support_messages_user ON support_messages(user_id);

  CREATE TABLE IF NOT EXISTS notifications (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL REFERENCES users(id),
    type TEXT NOT NULL,
    title TEXT NOT NULL,
    body TEXT,
    data TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  CREATE INDEX IF NOT EXISTS idx_notifications_user ON notifications(user_id);

  -- Dispatch-behavior preferences a driver sets separately from their
  -- vehicle capability data (driver_vehicles) — what they *want*, not
  -- what their truck *is*. 1:1 with users, created lazily on first save.
  CREATE TABLE IF NOT EXISTS driver_preferences (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id INTEGER NOT NULL UNIQUE REFERENCES users(id),
    auto_offers_enabled INTEGER NOT NULL DEFAULT 1,
    min_price REAL,
    max_distance_km REAL,
    preferred_regions TEXT,
    preferred_cargo_types TEXT,
    working_hours_start TEXT,
    working_hours_end TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now')),
    updated_at TEXT NOT NULL DEFAULT (datetime('now'))
  );

  -- One row per candidate ALIGO considered for a listing's auto-dispatch —
  -- doubles as the full dispatch history/audit trail (ordered by
  -- listing_id, round, sent_at), no separate history table needed.
  CREATE TABLE IF NOT EXISTS offers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    listing_id INTEGER NOT NULL REFERENCES cargo_listings(id),
    driver_id INTEGER NOT NULL REFERENCES users(id),
    match_score REAL NOT NULL,
    match_breakdown TEXT,
    round INTEGER NOT NULL DEFAULT 1,
    status TEXT NOT NULL DEFAULT 'pending',
    sent_at TEXT NOT NULL DEFAULT (datetime('now')),
    expires_at TEXT NOT NULL,
    responded_at TEXT
  );

  CREATE INDEX IF NOT EXISTS idx_offers_pending_expiry ON offers(status, expires_at);
  CREATE INDEX IF NOT EXISTS idx_offers_driver_pending ON offers(driver_id, status);
  CREATE INDEX IF NOT EXISTS idx_offers_listing ON offers(listing_id);
`);

// CREATE TABLE IF NOT EXISTS doesn't retroactively add columns to a users
// table that already existed on disk, so migrate any that are missing.
const existingUserColumns = new Set(
  db.prepare('PRAGMA table_info(users)').all().map((c) => c.name)
);
for (const [name, type] of Object.entries({
  role: 'TEXT',
  phone: 'TEXT',
  address: 'TEXT',
  age: 'INTEGER',
  lat: 'REAL',
  lng: 'REAL',
  fcm_token: 'TEXT',
  telegram_chat_id: 'TEXT',
  telegram_link_code: 'TEXT',
  telegram_link_code_expires_at: 'TEXT',
  telegram_language: 'TEXT',
  is_blocked: 'INTEGER NOT NULL DEFAULT 0',
  is_available: 'INTEGER NOT NULL DEFAULT 0',
  available_dropoff_label: 'TEXT',
  available_dropoff_lat: 'REAL',
  available_dropoff_lng: 'REAL',
  available_departs_at: 'TEXT',
  availability_updated_at: 'TEXT',
  notifications_last_read_at: 'TEXT',
  support_last_read_at: 'TEXT',
  // Phone+password is now the normal login method (see routes/auth.js);
  // email OTP is verification/recovery only. Nullable — an account
  // created before this (or via Google) simply hasn't set one yet.
  password_hash: 'TEXT',
})) {
  if (!existingUserColumns.has(name)) {
    db.exec(`ALTER TABLE users ADD COLUMN ${name} ${type}`);
  }
}

// One-time backfill so the unique index below doesn't collide on old
// rows that stored "no phone yet" as '' instead of NULL, then the index
// itself — phone is the login identifier now, so it must be unique, but
// plenty of existing/legacy rows still have no phone on file at all.
db.exec("UPDATE users SET phone = NULL WHERE phone = ''");
db.exec('CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone) WHERE phone IS NOT NULL');

const existingCargoColumns = new Set(
  db.prepare('PRAGMA table_info(cargo_listings)').all().map((c) => c.name)
);
for (const [name, type] of Object.entries({
  driver_lat: 'REAL',
  driver_lng: 'REAL',
  driver_location_updated_at: 'TEXT',
  requires_refrigeration: 'INTEGER NOT NULL DEFAULT 0',
  requires_side_rear_tent: 'INTEGER NOT NULL DEFAULT 0',
  requires_lift: 'INTEGER NOT NULL DEFAULT 0',
  requires_tie_down_straps: 'INTEGER NOT NULL DEFAULT 0',
  weight_tons: 'REAL',
  pickup_deadline: 'TEXT',
  route_distance_km: 'REAL',
  route_duration_min: 'REAL',
  contact_phone: 'TEXT',
  contact_phone_2: 'TEXT',
  completed_at: 'TEXT',
  dispatch_mode: "TEXT NOT NULL DEFAULT 'manual'",
  dispatch_status: "TEXT NOT NULL DEFAULT 'idle'",
  max_price: 'REAL',
  min_driver_rating: 'REAL',
  preferred_driver_ids: 'TEXT',
  excluded_driver_ids: 'TEXT',
  auto_assign: 'INTEGER NOT NULL DEFAULT 1',
  dispatch_batch_size: 'INTEGER NOT NULL DEFAULT 1',
  offer_ttl_seconds: 'INTEGER NOT NULL DEFAULT 300',
})) {
  if (!existingCargoColumns.has(name)) {
    db.exec(`ALTER TABLE cargo_listings ADD COLUMN ${name} ${type}`);
  }
}

db.exec('CREATE INDEX IF NOT EXISTS idx_cargo_dispatch ON cargo_listings(dispatch_mode, dispatch_status, status)');

const existingVehicleColumns = new Set(
  db.prepare('PRAGMA table_info(driver_vehicles)').all().map((c) => c.name)
);
for (const [name, type] of Object.entries({
  capacity_tons: 'REAL',
})) {
  if (!existingVehicleColumns.has(name)) {
    db.exec(`ALTER TABLE driver_vehicles ADD COLUMN ${name} ${type}`);
  }
}

async function get(sql, params = []) {
  return db.prepare(sql).get(...params);
}

async function all(sql, params = []) {
  return db.prepare(sql).all(...params);
}

async function run(sql, params = []) {
  const info = db.prepare(sql).run(...params);
  return { lastInsertRowid: info.lastInsertRowid, changes: info.changes };
}

module.exports = { get, all, run };
