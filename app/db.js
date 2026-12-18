const { Pool } = require('pg');

const useDatabase = Boolean(process.env.DB_HOST);
let pool = null;

// In-memory demo store for local/offline mode without RDS
const demoBookings = [
  {
    id: 'TG-DOOM-1001',
    customer_name: 'Tanay Gaikwad',
    email: 'tanay@example.com',
    cinema: 'IMAX 3D — Phoenix Marketcity, Pune',
    showtime: '7:30 PM',
    show_date: '2026-12-18',
    seats: ['E5', 'E6'],
    tier: 'Multiverse VIP',
    total_amount: 1400,
    created_at: new Date().toISOString()
  }
];

async function initDb() {
  if (!useDatabase) {
    console.log('[DB] No DB_HOST configured. Running in demo-mode with in-memory store.');
    return { mode: 'demo-mode' };
  }
  pool = new Pool({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 5432),
    database: process.env.DB_NAME || 'tanay_gaikwad_db',
    user: process.env.DB_USER || 'postgres',
    password: process.env.DB_PASSWORD || '',
    ssl: process.env.DB_SSL === 'true' ? { rejectUnauthorized: false } : false,
    connectionTimeoutMillis: 5000,
    max: 10
  });
  await pool.query(`
    CREATE TABLE IF NOT EXISTS bookings (
      id VARCHAR(32) PRIMARY KEY,
      customer_name VARCHAR(120) NOT NULL,
      email VARCHAR(160) NOT NULL,
      cinema VARCHAR(160) NOT NULL,
      showtime VARCHAR(32) NOT NULL,
      show_date VARCHAR(20) NOT NULL,
      seats TEXT[] NOT NULL,
      tier VARCHAR(60) NOT NULL,
      total_amount INTEGER NOT NULL,
      created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );
  `);
  console.log('[DB] Connected to PostgreSQL and ensured bookings table.');
  return { mode: 'postgresql' };
}

async function getBookings() {
  if (!useDatabase || !pool) return [...demoBookings].reverse();
  const res = await pool.query('SELECT * FROM bookings ORDER BY created_at DESC');
  return res.rows;
}

async function createBooking(b) {
  if (!useDatabase || !pool) {
    const rec = { ...b, created_at: new Date().toISOString() };
    demoBookings.push(rec);
    return rec;
  }
  const res = await pool.query(
    `INSERT INTO bookings (id, customer_name, email, cinema, showtime, show_date, seats, tier, total_amount)
     VALUES ($1,$2,$3,$4,$5,$6,$7,$8,$9) RETURNING *`,
    [b.id, b.customer_name, b.email, b.cinema, b.showtime, b.show_date, b.seats, b.tier, b.total_amount]
  );
  return res.rows[0];
}

async function deleteBooking(id) {
  if (!useDatabase || !pool) {
    const idx = demoBookings.findIndex((b) => b.id === id);
    if (idx === -1) return false;
    demoBookings.splice(idx, 1);
    return true;
  }
  const res = await pool.query('DELETE FROM bookings WHERE id = $1', [id]);
  return res.rowCount > 0;
}

async function getOccupiedSeats(cinema, showtime) {
  const bookings = await getBookings();
  const seats = [];
  for (const b of bookings) {
    if ((!cinema || b.cinema === cinema) && (!showtime || b.showtime === showtime)) {
      seats.push(...b.seats);
    }
  }
  return Array.from(new Set(seats));
}

async function initDbWithRetry(attempts = 24, delayMs = 5000) {
  for (let i = 1; i <= attempts; i++) {
    try { return await initDb(); }
    catch (err) {
      console.error(`[DB] init attempt ${i}/${attempts} failed: ${err.message}`);
      if (i === attempts) throw err;
      await new Promise((r) => setTimeout(r, delayMs));
    }
  }
}

module.exports = { initDb, initDbWithRetry, getBookings, createBooking, deleteBooking, getOccupiedSeats, isDbEnabled: () => useDatabase };
