const express = require('express');
const db = require('../lib/db');
const { verifyToken } = require('../middleware/auth');

const router = express.Router();

// GET /subscription/status
// Returns the cached App Store subscription state for the authenticated device.
// This is OPTIONAL — the iOS app's source of truth for entitlement is local
// StoreKit (Transaction.currentEntitlements). This endpoint is useful as a
// cross-device backup and for server-side analytics. For it to be populated,
// the App Store Server Notifications webhook must be configured AND the iOS
// purchase must set `appAccountToken` to the device's UUID (see BACKEND_SETUP).
router.get('/status', verifyToken, async (req, res) => {
    try {
        const result = await db.query(
            'SELECT product_id, status, expires_at FROM subscriptions WHERE device_id = $1',
            [req.deviceId]
        );

        if (result.rowCount === 0) {
            return res.json({ isPro: false, productId: null, status: 'none', expiresAt: null });
        }

        const s = result.rows[0];
        const isActive = s.status === 'active'
            && (!s.expires_at || new Date(s.expires_at) > new Date());

        res.json({
            isPro:     isActive,
            productId: s.product_id,
            status:    s.status,
            expiresAt: s.expires_at,
        });
    } catch (err) {
        console.error('/subscription/status:', err);
        res.status(500).json({ error: 'Could not fetch subscription status.' });
    }
});

module.exports = router;
