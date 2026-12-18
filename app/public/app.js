const rows = ['A', 'B', 'C', 'D', 'E', 'F'];
const cols = [1, 2, 3, 4, 5, 6, 7, 8];
let selectedSeats = [];
let occupiedSeats = [];

const cinemaSelect = document.getElementById('cinemaSelect');
const showtimeSelect = document.getElementById('showtimeSelect');
const tierSelect = document.getElementById('tierSelect');
const seatGrid = document.getElementById('seatGrid');

async function loadStatus() {
  const res = await fetch('/api/status');
  const data = await res.json();
  document.getElementById('healthBadge').textContent = `• ${data.application} • ${data.database}`;
  document.getElementById('statApp').textContent = data.application;
  document.getElementById('statDb').textContent = data.database;
  document.getElementById('statBookings').textContent = data.totalBookings;
  document.getElementById('statRevenue').textContent = `₹${data.totalRevenue}`;
}

async function loadSeats() {
  const url = `/api/seats?cinema=${encodeURIComponent(cinemaSelect.value)}&showtime=${encodeURIComponent(showtimeSelect.value)}`;
  const res = await fetch(url);
  const data = await res.json();
  occupiedSeats = data.occupied || [];
  selectedSeats = selectedSeats.filter(s => !occupiedSeats.includes(s));
  renderSeats();
  updateSummary();
}

function renderSeats() {
  seatGrid.innerHTML = '';
  for (const r of rows) {
    for (const c of cols) {
      const code = `${r}${c}`;
      const div = document.createElement('div');
      div.className = 'seat';
      div.textContent = code;
      if (occupiedSeats.includes(code)) {
        div.classList.add('occupied');
      } else {
        if (selectedSeats.includes(code)) div.classList.add('selected');
        div.addEventListener('click', () => {
          if (selectedSeats.includes(code)) {
            selectedSeats = selectedSeats.filter(s => s !== code);
          } else {
            selectedSeats.push(code);
          }
          renderSeats();
          updateSummary();
        });
      }
      seatGrid.appendChild(div);
    }
  }
}

function updateSummary() {
  const price = Number(tierSelect.value);
  document.getElementById('selectedSeatsText').textContent = selectedSeats.length ? selectedSeats.join(', ') : 'None';
  document.getElementById('totalAmountText').textContent = `₹${selectedSeats.length * price}`;
}

async function loadBookings() {
  const res = await fetch('/api/bookings');
  const data = await res.json();
  const list = document.getElementById('bookingsList');
  if (!data.bookings.length) {
    list.innerHTML = '<p style="color:#94a3b8;">No bookings yet.</p>';
    return;
  }
  list.innerHTML = data.bookings.map(b => `
    <div class="booking-item">
      <div>
        <strong>${b.id}</strong> — ${b.customer_name} (${b.seats.join(', ')})<br/>
        <span style="font-size:12px;color:#94a3b8;">${b.cinema} • ${b.showtime} • ${b.tier} • ₹${b.total_amount}</span>
      </div>
      <button class="btn-del" onclick="cancelBooking('${b.id}')">Cancel</button>
    </div>
  `).join('');
}

window.cancelBooking = async (id) => {
  await fetch(`/api/bookings/${id}`, { method: 'DELETE' });
  await Promise.all([loadStatus(), loadSeats(), loadBookings()]);
};

document.getElementById('bookingForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  if (!selectedSeats.length) return alert('Please select at least one seat.');
  const tierOption = tierSelect.options[tierSelect.selectedIndex];
  const payload = {
    customer_name: document.getElementById('custName').value.trim(),
    email: document.getElementById('custEmail').value.trim(),
    cinema: cinemaSelect.value,
    showtime: showtimeSelect.value,
    show_date: '2026-12-18',
    seats: selectedSeats,
    tier: tierOption.dataset.name,
    total_amount: selectedSeats.length * Number(tierSelect.value)
  };
  const res = await fetch('/api/bookings', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload)
  });
  const data = await res.json();
  if (res.ok) {
    const b = data.booking;
    const t = document.getElementById('ticketResult');
    t.classList.remove('hidden');
    t.innerHTML = `<strong>E-Ticket Confirmed! (${b.id})</strong><br/>Guest: ${b.customer_name}<br/>Seats: ${b.seats.join(', ')}<br/>Total: ₹${b.total_amount}`;
    selectedSeats = [];
    await Promise.all([loadStatus(), loadSeats(), loadBookings()]);
  }
});

cinemaSelect.addEventListener('change', loadSeats);
showtimeSelect.addEventListener('change', loadSeats);
tierSelect.addEventListener('change', updateSummary);
document.getElementById('refreshBtn').addEventListener('click', () => {
  loadStatus(); loadSeats(); loadBookings();
});

loadStatus();
loadSeats();
loadBookings();
