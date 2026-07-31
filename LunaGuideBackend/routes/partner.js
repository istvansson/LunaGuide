const express = require('express');
const { v4: uuidv4 } = require('uuid');
const db = require('../lib/db');
const { verifyToken, verifyPairMembership } = require('../middleware/auth');

const router = express.Router();

// Unambiguous alphabet (no 0/O, 1/I) for human-typed invite codes.
const CODE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

function randomCode(len = 6) {
    let code = '';
    for (let i = 0; i < len; i++) {
        code += CODE_ALPHABET[Math.floor(Math.random() * CODE_ALPHABET.length)];
    }
    return code;
}

// POST /partner/create
// Generates a collision-free invite code (retries on the UNIQUE constraint).
router.post('/create', verifyToken, async (req, res) => {
    const pairId = uuidv4();

    for (let attempt = 0; attempt < 5; attempt++) {
        const inviteCode = randomCode();
        try {
            await db.query(
                'INSERT INTO partner_pairs (pair_id, invite_code, device_id_1) VALUES ($1, $2, $3)',
                [pairId, inviteCode, req.deviceId]
            );
            return res.json({ pairId, inviteCode });
        } catch (err) {
            // 23505 = unique_violation → retry with a fresh code
            if (err.code === '23505' && attempt < 4) continue;
            console.error('/partner/create:', err);
            return res.status(500).json({ error: 'Could not create partner pair.' });
        }
    }
    res.status(500).json({ error: 'Could not generate a unique invite code.' });
});

// POST /partner/join
router.post('/join', verifyToken, async (req, res) => {
    const { inviteCode } = req.body;
    if (!inviteCode) return res.status(400).json({ error: 'inviteCode required.' });

    try {
        // Prevent a device from joining its own pair, and from re-joining a full pair.
        const result = await db.query(
            `UPDATE partner_pairs
             SET device_id_2 = $1
             WHERE UPPER(invite_code) = UPPER($2)
               AND device_id_2 IS NULL
               AND device_id_1 <> $1
             RETURNING pair_id`,
            [req.deviceId, inviteCode]
        );
        if (result.rowCount === 0) {
            return res.status(404).json({ error: 'Invalid, already-used, or own invite code.' });
        }
        res.json({ pairId: result.rows[0].pair_id, status: 'connected' });
    } catch (err) {
        console.error('/partner/join:', err);
        res.status(500).json({ error: 'Could not join partner pair.' });
    }
});

// POST /partner/snapshot
router.post('/snapshot', verifyToken, verifyPairMembership, async (req, res) => {
    const { phase, phaseEmoji, energyLevel, partnerTip, phaseDescription } = req.body;

    try {
        await db.query(
            `INSERT INTO partner_snapshots
               (pair_id, phase, phase_emoji, energy_level, partner_tip, phase_description, updated_at)
             VALUES ($1,$2,$3,$4,$5,$6,NOW())
             ON CONFLICT (pair_id) DO UPDATE
               SET phase=$2, phase_emoji=$3, energy_level=$4,
                   partner_tip=$5, phase_description=$6, updated_at=NOW()`,
            [req.pairId, phase, phaseEmoji, energyLevel, partnerTip, phaseDescription]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/partner/snapshot:', err);
        res.status(500).json({ error: 'Could not save snapshot.' });
    }
});

// GET /partner/snapshot/:pairId
router.get('/snapshot/:pairId', verifyToken, verifyPairMembership, async (req, res) => {
    try {
        const result = await db.query(
            'SELECT * FROM partner_snapshots WHERE pair_id = $1',
            [req.pairId]
        );
        if (result.rowCount === 0) return res.status(404).json({ error: 'No snapshot yet.' });
        const s = result.rows[0];
        res.json({
            phase:            s.phase,
            phaseEmoji:       s.phase_emoji,
            energyLevel:      s.energy_level,
            partnerTip:       s.partner_tip,
            phaseDescription: s.phase_description,
            updatedAt:        s.updated_at,
        });
    } catch (err) {
        console.error('/partner/snapshot GET:', err);
        res.status(500).json({ error: 'Could not fetch snapshot.' });
    }
});

// DELETE /partner/disconnect  (pairId in body)
router.delete('/disconnect', verifyToken, verifyPairMembership, async (req, res) => {
    try {
        await db.query('DELETE FROM partner_snapshots WHERE pair_id = $1', [req.pairId]);
        await db.query('DELETE FROM grocery_items     WHERE pair_id = $1', [req.pairId]);
        await db.query('DELETE FROM partner_phones     WHERE pair_id = $1', [req.pairId]);
        await db.query('DELETE FROM partner_pairs      WHERE pair_id = $1', [req.pairId]);
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/partner/disconnect:', err);
        res.status(500).json({ error: 'Could not disconnect.' });
    }
});

module.exports = router;
