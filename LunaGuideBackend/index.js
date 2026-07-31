require('dotenv').config();

const requiredEnv = ['JWT_SECRET', 'APP_SECRET'];
for (const key of requiredEnv) {
    if (!process.env[key]) {
        console.error(`❌ Missing required env: ${key}`);
        process.exit(1);
    }
}

const fs      = require('fs');
const path    = require('path');
const express = require('express');
const cors    = require('cors');
const helmet  = require('helmet');

const db = require('./lib/db');
const { generalLimiter } = require('./middleware/rateLimit');

const app  = express();
const port = process.env.PORT || 3000;

// Behind Railway's proxy — required for correct req.ip in rate limiting.
app.set('trust proxy', 1);

// ── Schema init ───────────────────────────────────────────────────────────────
async function initDB() {
    const schema = fs.readFileSync(path.join(__dirname, 'db', 'schema.sql'), 'utf8');
    await db.query(schema);
    console.log('✅ DB schema ready');
}

// ── Global middleware ───────────────────────────────────────────────────────
app.use(helmet());

// CORS: native iOS clients don't send Origin, so '*' is fine. Restrict via
// ALLOWED_ORIGINS (comma-separated) if you ever add a web client.
const allowed = (process.env.ALLOWED_ORIGINS || '*').split(',').map(s => s.trim());
app.use(cors({ origin: allowed.includes('*') ? true : allowed }));

app.use(express.json({ limit: '64kb' }));
app.use(generalLimiter);

// ── Health check ──────────────────────────────────────────────────────────────
app.get('/health', (req, res) => {
    res.json({ status: 'ok', ts: new Date().toISOString() });
});

// ── Routes ────────────────────────────────────────────────────────────────────
app.use('/auth',         require('./routes/auth'));
app.use('/partner',      require('./routes/partner'));
app.use('/referral',     require('./routes/referral'));
app.use('/grocery',      require('./routes/grocery'));
app.use('/community',    require('./routes/community'));
app.use('/subscription', require('./routes/subscription'));
app.use('/webhooks',     require('./routes/webhooks'));

// ── 404 + error handler ─────────────────────────────────────────────────────
app.use((req, res) => res.status(404).json({ error: 'Not found.' }));

app.use((err, req, res, _next) => {
    console.error('Unhandled error:', err);
    res.status(500).json({ error: 'Internal server error.' });
});

// ── Start ─────────────────────────────────────────────────────────────────────
let server;
(async () => {
    try {
        if (process.env.DATABASE_URL) {
            if (process.env.SKIP_DB_INIT === 'true') {
                console.log('ℹ️  SKIP_DB_INIT=true — schema init kihagyva.');
            } else {
                await initDB();
            }
        } else {
            console.warn('⚠️  DATABASE_URL not set — running without database.');
        }
        server = app.listen(port, () => {
            console.log(`🌙 LunaGuide backend running on port ${port}`);
        });
    } catch (err) {
        console.error('Failed to start:', err);
        process.exit(1);
    }
})();

function shutdown(signal) {
    console.log(`${signal} received — shutting down gracefully...`);
    server?.close(async () => {
        try { await db.end?.(); } catch {}
        process.exit(0);
    });
    setTimeout(() => process.exit(1), 10_000).unref();
}
process.on('SIGTERM', () => shutdown('SIGTERM'));
process.on('SIGINT',  () => shutdown('SIGINT'));

module.exports = app;
