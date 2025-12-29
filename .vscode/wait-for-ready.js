const net = require('net');

// Get host and port from environment variables, with defaults
const port = process.env.DEBUG_PORT || 9000;
const host = process.env.DEBUG_HOST || '127.0.0.1';

const MAX_RETRIES = 60; // ~30 seconds
const RETRY_DELAY = 500; // ms

let retries = 0;

console.log(`⏳ Waiting for application to be ready on ${host}:${port}...`);

function tryConnect() {
  const socket = new net.Socket();

  // On successful connection
  socket.on('connect', () => {
    console.log(`✔ Application is ready on ${host}:${port}.`);
    socket.end();
    process.exit(0);
  });

  // On connection error
  socket.on('error', (err) => {
    socket.destroy();
    if (err.code === 'ECONNREFUSED' && retries < MAX_RETRIES) {
      retries++;
      setTimeout(tryConnect, RETRY_DELAY);
    } else {
      console.error(`❌ Could not connect to ${host}:${port} after ${MAX_RETRIES} retries.`);
      console.error(err.message);
      process.exit(1);
    }
  });

  socket.connect(port, host);
}

tryConnect();
