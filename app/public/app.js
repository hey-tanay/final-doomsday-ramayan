const ROWS = ['A','B','C','D','E','F','G','H'];
const COLS = 10;
const selected = new Set();
let occupied = new Set();

const $ = (id) => document.getElementById(id);
const cinemaSelect = $('cinemaSelect');
const showtimeSelect = $('showtimeSelect');
const showDate = $('showDate');
const tierSelect = $('tierSelect');

showDate.value = new Date().toISOString().slice(0, 10);

function pricePerSeat() {
  return Number(tierSelect.selectedOptions[0].dataset.price || 500);
}

function renderSeats() {
  const grid = $('seatGrid');
  grid.innerHTML = '';
  for (const row of ROWS) {
    for (let col = 1; col <= COLS; col++) {
      const id = `${row}${col}`;
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'seat' + (occupied.has(id) ? ' occupied' : selected.has(id) ? ' selected' : '');
      btn.textContent = id;
      btn.disabled = occupied.has(id);
      btn.onclick = () => {
        selected.has(id) ? selected.delete(id) : selected.add(id);
        renderSeats(); renderSummary();
      };
      grid.appendChild(btn);
    }
  }
}

function renderSummary() {
  const seats = [...selected].sort();
  $('selectedSeatsText').textContent = seats.length ? seats.join(', ') : 'none selected';
  $('totalAmountText').textContent = '₹' + (seats.length * pricePerSeat()).toLocaleString('en-IN');
}

async function loadOccupied() {
  const q = new URLSearchParams({ cinema: cinemaSelect.value, showtime: showtimeSelect.value });
  try {
    const res = await fetch(`/api/seats?${q}`);
    const data = await res.json();
    occupied = new Set(data.occupied || []);
  } catch { occupied = new Set(); }
  for (const s of [...selected]) if (occupied.has(s)) selected.delete(s);
  renderSeats(); renderSummary();
}

async function loadStatus() {
  try {
    const [health, status] = await Promise.all([
      fetch('/health').then(r => r.json()),
      fetch('/api/status').then(r => r.json())
    ]);
    const badge = $('healthBadge');
    badge.textContent = '● ' + health.status + ' · ' + health.version;
    badge.classList.add('ok');
    $('statBookings').textContent = status.totalBookings;
    $('statSeats').textContent = status.totalSeatsBooked;
    $('statRevenue').textContent = '₹' + Number(status.totalRevenue).toLocaleString('en-IN');
    $('statDb').textContent = status.database;
  } catch {
    $('healthBadge').textContent = '● offline';
  }
}

async function loadBookings() {
  const list = $('bookingsList');
  try {
    const { bookings } = await fetch('/api/bookings').then(r => r.json());
    list.innerHTML = bookings.length ? '' : '<div class="booking">No bookings yet — be the first in Ayodhya.</div>';
    for (const b of bookings.slice(0, 8)) {
      const div = document.createElement('div');
      div.className = 'booking';
      div.innerHTML = `<div><b>${b.id}</b> · ${b.customer_name}
        <small>${b.cinema} · ${b.showtime} · Seats ${(b.seats || []).join(', ')} · ${b.tier} · ₹${b.total_amount}</small></div>`;
      const del = document.createElement('button');
      del.textContent = 'Cancel';
      del.onclick = async () => {
        await fetch(`/api/bookings/${b.id}`, { method: 'DELETE' });
        refreshAll();
      };
      div.appendChild(del);
      list.appendChild(div);
    }
  } catch {
    list.innerHTML = '<div class="booking">Could not load bookings.</div>';
  }
}

function refreshAll() { loadStatus(); loadOccupied(); loadBookings(); }

$('bookingForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const result = $('ticketResult');
  if (!selected.size) {
    result.innerHTML = '<div class="error">Please select at least one seat.</div>';
    return;
  }
  const seats = [...selected].sort();
  const payload = {
    customer_name: $('custName').value.trim(),
    email: $('custEmail').value.trim(),
    cinema: cinemaSelect.value,
    showtime: showtimeSelect.value,
    show_date: showDate.value,
    seats,
    tier: tierSelect.value,
    total_amount: seats.length * pricePerSeat()
  };
  try {
    const res = await fetch('/api/bookings', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload)
    });
    const data = await res.json();
    if (!res.ok) throw new Error(data.error || 'Booking failed');
    const b = data.booking;
    result.innerHTML = `<div class="ticket">🪔 <b>Booking confirmed!</b><br>
      Ticket <b>${b.id}</b> · ${b.customer_name}<br>
      ${b.cinema}<br>${b.show_date} · ${b.showtime} · Seats ${seats.join(', ')}<br>
      ${b.tier} · Total ₹${b.total_amount}</div>`;
    selected.clear();
    refreshAll();
  } catch (err) {
    result.innerHTML = `<div class="error">${err.message}</div>`;
  }
});

cinemaSelect.onchange = loadOccupied;
showtimeSelect.onchange = loadOccupied;
tierSelect.onchange = renderSummary;
$('refreshBtn').onclick = refreshAll;

refreshAll();
