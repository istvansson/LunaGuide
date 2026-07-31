const { Pool } = require('pg');

// Single shared connection pool used across all routes.
// Railway injects DATABASE_URL automatically when a PostgreSQL service is added.
const db = new Pool({
    connectionString: process.env.DATABASE_URL,
    // Railway's managed Postgres terminates TLS at the proxy; ssl is generally
    // not required on the internal network. Enable here if your provider needs it:
    // ssl: { rejectUnauthorized: false },
});

db.on('error', (err) => {
    console.error('Unexpected idle Postgres client error:', err);
});

module.exports = db;
