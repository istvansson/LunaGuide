const express = require('express');
const db = require('../lib/db');
const { verifyToken, verifyPairMembership } = require('../middleware/auth');

const router = express.Router();

// Every grocery route is scoped to a pair and requires pair membership.
// Shapes the JSON to match the iOS `SharedGroceryItem` model exactly
// (snake_case keys + created_at), so the app decodes without changes.
function serializeItem(r) {
    return {
        id:         r.id,
        name:       r.name,
        added_by:   r.added_by,
        is_checked: r.is_checked,
        created_at: r.created_at,
    };
}

// GET /grocery/:pairId
router.get('/:pairId', verifyToken, verifyPairMembership, async (req, res) => {
    try {
        const result = await db.query(
            `SELECT id, name, added_by, is_checked, created_at
             FROM grocery_items WHERE pair_id = $1 ORDER BY created_at ASC`,
            [req.pairId]
        );
        res.json({ items: result.rows.map(serializeItem) });
    } catch (err) {
        console.error('/grocery GET:', err);
        res.status(500).json({ error: 'Could not fetch grocery list.' });
    }
});

// POST /grocery/:pairId/add
router.post('/:pairId/add', verifyToken, verifyPairMembership, async (req, res) => {
    const { name, addedBy } = req.body;
    if (!name || typeof name !== 'string' || !name.trim()) {
        return res.status(400).json({ error: 'name required.' });
    }

    try {
        const result = await db.query(
            `INSERT INTO grocery_items (pair_id, name, added_by)
             VALUES ($1, $2, $3)
             RETURNING id, name, added_by, is_checked, created_at`,
            [req.pairId, name.trim().slice(0, 200), (addedBy || 'Unknown').slice(0, 100)]
        );
        res.json({ item: serializeItem(result.rows[0]) });
    } catch (err) {
        console.error('/grocery add:', err);
        res.status(500).json({ error: 'Could not add item.' });
    }
});

// PATCH /grocery/:pairId/check/:itemId
router.patch('/:pairId/check/:itemId', verifyToken, verifyPairMembership, async (req, res) => {
    const { isChecked } = req.body;
    try {
        await db.query(
            'UPDATE grocery_items SET is_checked = $1 WHERE id = $2 AND pair_id = $3',
            [!!isChecked, req.params.itemId, req.pairId]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/grocery check:', err);
        res.status(500).json({ error: 'Could not update item.' });
    }
});

// DELETE /grocery/:pairId/item/:itemId
router.delete('/:pairId/item/:itemId', verifyToken, verifyPairMembership, async (req, res) => {
    try {
        await db.query(
            'DELETE FROM grocery_items WHERE id = $1 AND pair_id = $2',
            [req.params.itemId, req.pairId]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/grocery delete item:', err);
        res.status(500).json({ error: 'Could not delete item.' });
    }
});

// DELETE /grocery/:pairId/clear-checked
router.delete('/:pairId/clear-checked', verifyToken, verifyPairMembership, async (req, res) => {
    try {
        await db.query(
            'DELETE FROM grocery_items WHERE pair_id = $1 AND is_checked = TRUE',
            [req.pairId]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/grocery clear-checked:', err);
        res.status(500).json({ error: 'Could not clear items.' });
    }
});

// PATCH /grocery/:pairId/phone
router.patch('/:pairId/phone', verifyToken, verifyPairMembership, async (req, res) => {
    const { phone } = req.body;
    try {
        await db.query(
            `INSERT INTO partner_phones (pair_id, phone, updated_at) VALUES ($1, $2, NOW())
             ON CONFLICT (pair_id) DO UPDATE SET phone = $2, updated_at = NOW()`,
            [req.pairId, phone ? String(phone).slice(0, 40) : null]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/grocery phone PATCH:', err);
        res.status(500).json({ error: 'Could not save phone.' });
    }
});

// GET /grocery/:pairId/phone
router.get('/:pairId/phone', verifyToken, verifyPairMembership, async (req, res) => {
    try {
        const result = await db.query(
            'SELECT phone FROM partner_phones WHERE pair_id = $1',
            [req.pairId]
        );
        res.json({ phone: result.rows[0]?.phone ?? null });
    } catch (err) {
        console.error('/grocery phone GET:', err);
        res.status(500).json({ error: 'Could not fetch phone.' });
    }
});

module.exports = router;
