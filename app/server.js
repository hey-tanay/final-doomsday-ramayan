const express = require('express');
const path = require('path');
const db = require('./db');

const app = express();
const PORT = Number(process.env.PORT || 3000);
const APP_VERSION = process.env.APP_VERSION || 'v2-doomsday';

app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

app.get('/health', (_req, res) => {
  res.json({
    status: 'healthy',
    brand: 'Tanay Gaikwad',
    project: 'Avengers: Doomsday 3-Tier Ticket Booking',
    database: db.isDbEnabled() ? 'postgresql' : 'demo-mode',
    version: APP_VERSION,
    timestamp: new Date().toISOString()
  });
});

app.get('/api/status', async (_req, res) => {
  const bookings = await db.getBookings();
  const totalSeatsBooked = bookings.reduce((acc, b) => acc + (b.seats ? b.seats.length : 0), 0);
  const totalRevenue = bookings.reduce((acc, b) => acc + Number(b.total_amount || 0), 0);
  res.json({
    application: 'healthy',
    brand: 'Tanay Gaikwad',
    database: db.isDbEnabled() ? 'postgresql' : 'demo-mode',
    version: APP_VERSION,
    totalBookings: bookings.length,
    totalSeatsBooked,
    totalRevenue
  });
});

app.get('/api/seats', async (req, res) => {
  const { cinema, showtime } = req.query;
  const occupied = await db.getOccupiedSeats(cinema, showtime);
  res.json({ occupied });
});

app.get('/api/bookings', async (_req, res) => {
  const bookings = await db.getBookings();
  res.json({ bookings });
});

app.post('/api/bookings', async (req, res) => {
  const { customer_name, email, cinema, showtime, show_date, seats, tier, total_amount } = req.body;
  if (!customer_name || !email || !Array.isArray(seats) || seats.length === 0) {
    return res.status(400).json({ error: 'customer_name, email, and at least one seat are required.' });
  }
  const id = 'TG-DOOM-' + Math.floor(1000 + Math.random() * 9000);
  const created = await db.createBooking({
    id,
    customer_name,
    email,
    cinema: cinema || 'IMAX 3D — Phoenix Marketcity, Pune',
    showtime: showtime || '7:30 PM',
    show_date: show_date || '2026-12-18',
    seats,
    tier: tier || 'Standard',
    total_amount: Number(total_amount || seats.length * 450)
  });
  res.status(201).json({ booking: created });
});

app.delete('/api/bookings/:id', async (req, res) => {
  const ok = await db.deleteBooking(req.params.id);
  if (!ok) return res.status(404).json({ error: 'Booking not found' });
  res.json({ deleted: true, id: req.params.id });
});

if (require.main === module) {
  // Listen FIRST so the ALB health check passes even while RDS is still
  // starting. DB init retries in the background; never exit on DB failure.
  app.listen(PORT, '0.0.0.0', () => console.log(`Tanay Gaikwad - Avengers: Doomsday server running on port ${PORT}`));
  db.initDbWithRetry().catch((err) => console.error('DB init still failing (app stays up):', err.message));
}

module.exports = app;
