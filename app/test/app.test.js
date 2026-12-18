const test = require('node:test');
const assert = require('node:assert/strict');
const app = require('../server');

async function withServer(run) {
  const server = app.listen(0);
  const { port } = server.address();
  try { await run(`http://127.0.0.1:${port}`); }
  finally { await new Promise((resolve) => server.close(resolve)); }
}

test('GET /health returns healthy status', async () => {
  await withServer(async (base) => {
    const response = await fetch(`${base}/health`);
    const body = await response.json();
    assert.equal(response.status, 200);
    assert.equal(body.status, 'healthy');
    assert.equal(body.brand, 'Tanay Gaikwad');
  });
});

test('POST /api/bookings validates required fields', async () => {
  await withServer(async (base) => {
    const response = await fetch(`${base}/api/bookings`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ customer_name: 'Ulhas' })
    });
    assert.equal(response.status, 400);
  });
});

test('POST and GET /api/bookings work in demo mode', async () => {
  await withServer(async (base) => {
    const create = await fetch(`${base}/api/bookings`, {
      method: 'POST', headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ customer_name: 'Test Engineer', email: 'test@example.com', seats: ['F5'], total_amount: 450 })
    });
    assert.equal(create.status, 201);
    const list = await fetch(`${base}/api/bookings`);
    const { bookings } = await list.json();
    assert.ok(bookings.some((b) => b.customer_name === 'Test Engineer'));
  });
});
