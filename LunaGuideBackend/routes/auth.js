const express = require('express');
const jwt     = require('jsonwebtoken');
const db      = require('../lib/db');
const { verifyAppSecret } = require('../middleware/auth');
const { registerLimiter } = require('../middleware/rateLimit');

const router = express.Router();

// POST /auth/register
// Header: X-App-Secret
// Body:   { deviceId: string }
// Returns: { token }  — JWT valid for 30 days
router.post('/register', registerLimiter, verifyAppSecret, async (req, res) => {
    const { deviceId } = req.body;
    if (!deviceId || typeof deviceId !== 'string' || deviceId.length > 200) {
        return res.status(400).json({ error: 'Valid deviceId required.' });
    }

    try {
        await db.query(
            'INSERT INTO devices (device_id) VALUES ($1) ON CONFLICT (device_id) DO NOTHING',
            [deviceId]
        );

        const token = jwt.sign(
            { sub: deviceId },
            process.env.JWT_SECRET,
            { expiresIn: '30d' }
        );

        res.json({ token });
    } catch (err) {
        console.error('/auth/register error:', err);
        res.status(500).json({ error: 'Registration failed.' });
    }
});

module.exports = router;
