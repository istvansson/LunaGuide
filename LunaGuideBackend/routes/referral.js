const express = require('express');
const db = require('../lib/db');
const { verifyToken } = require('../middleware/auth');

const router = express.Router();

// Configurable reward (days) per successful referral redemption.
const REWARD_DAYS = parseInt(process.env.REFERRAL_REWARD_DAYS, 10) || 7;

// POST /referral/register  — owner registers their own code
router.post('/register', verifyToken, async (req, res) => {
    const { code } = req.body;
    if (!code) return res.status(400).json({ error: 'code required.' });

    try {
        await db.query(
            'INSERT INTO referrals (code, owner_device_id) VALUES ($1, $2) ON CONFLICT (code) DO NOTHING',
            [String(code).toUpperCase(), req.deviceId]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/referral/register:', err);
        res.status(500).json({ error: 'Could not register code.' });
    }
});

// POST /referral/redeem  — a different device redeems someone's code (once)
router.post('/redeem', verifyToken, async (req, res) => {
    const { code } = req.body;
    if (!code) return res.status(400).json({ error: 'code required.' });

    const upperCode = String(code).toUpperCase();

    try {
        // 1. Claim the redemption. The PK (code, device) makes repeat redemptions
        //    by the same device impossible — no reward farming.
        const claim = await db.query(
            `INSERT INTO referral_redemptions (code, redeemer_device_id)
             VALUES ($1, $2)
             ON CONFLICT DO NOTHING
             RETURNING 1`,
            [upperCode, req.deviceId]
        );
        if (claim.rowCount === 0) {
            return res.status(409).json({ error: 'You already redeemed this code.' });
        }

        // 2. Credit the owner (not own code, code must exist).
        const result = await db.query(
            `UPDATE referrals
             SET total_uses = total_uses + 1,
                 reward_days = reward_days + $1
             WHERE code = $2 AND owner_device_id <> $3
             RETURNING reward_days`,
            [REWARD_DAYS, upperCode, req.deviceId]
        );

        if (result.rowCount === 0) {
            // Invalid or own code → roll back the claim so a valid retry is possible.
            await db.query(
                'DELETE FROM referral_redemptions WHERE code = $1 AND redeemer_device_id = $2',
                [upperCode, req.deviceId]
            );
            return res.status(404).json({ error: 'Code not found or own code.' });
        }

        res.json({
            status: 'ok',
            rewardDays: REWARD_DAYS,
            message: `Referral applied! ${REWARD_DAYS} Pro days added.`
        });
    } catch (err) {
        console.error('/referral/redeem:', err);
        res.status(500).json({ error: 'Could not redeem code.' });
    }
});

// GET /referral/stats  — stats for the authenticated device only.
// (Path-param deviceId removed: a device may only read its own stats.)
router.get('/stats', verifyToken, async (req, res) => {
    try {
        const result = await db.query(
            'SELECT total_uses, reward_days FROM referrals WHERE owner_device_id = $1',
            [req.deviceId]
        );
        const row = result.rows[0] ?? { total_uses: 0, reward_days: 0 };
        res.json({ totalReferrals: row.total_uses, totalRewardDays: row.reward_days });
    } catch (err) {
        console.error('/referral/stats:', err);
        res.status(500).json({ error: 'Could not fetch stats.' });
    }
});

// Backward-compatible alias: GET /referral/stats/:deviceId
// Ignores the path param and always returns the caller's own stats,
// so the existing iOS call site keeps working without leaking other users' data.
router.get('/stats/:deviceId', verifyToken, async (req, res) => {
    try {
        const result = await db.query(
            'SELECT total_uses, reward_days FROM referrals WHERE owner_device_id = $1',
            [req.deviceId]
        );
        const row = result.rows[0] ?? { total_uses: 0, reward_days: 0 };
        res.json({ totalReferrals: row.total_uses, totalRewardDays: row.reward_days });
    } catch (err) {
        console.error('/referral/stats/:deviceId:', err);
        res.status(500).json({ error: 'Could not fetch stats.' });
    }
});

module.exports = router;
