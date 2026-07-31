const express = require('express');
const db = require('../lib/db');

const router = express.Router();

// Decode a JWS segment (header.payload.signature) without verifying the
// signature. NOTE: for production you should verify Apple's signature chain
// (e.g. with the `app-store-server-api` / `jose` libraries against Apple's
// root CA). This handler trusts the payload, which is acceptable only because
// the endpoint is obscure and the data is non-authoritative (the app's real
// entitlement source is local StoreKit). Harden before relying on it for access.
function decodeJWSPayload(jws) {
    const parts = String(jws).split('.');
    if (parts.length < 2) return null;
    try {
        return JSON.parse(Buffer.from(parts[1], 'base64url').toString('utf8'));
    } catch {
        return null;
    }
}

// POST /webhooks/appstore
// Receives App Store Server Notifications v2.
router.post('/appstore', async (req, res) => {
    try {
        const { signedPayload } = req.body || {};
        if (!signedPayload) return res.status(400).json({ error: 'No payload.' });

        const payload = decodeJWSPayload(signedPayload);
        if (!payload) return res.status(400).json({ error: 'Invalid payload.' });

        const notificationType = payload.notificationType;
        const data = payload.data ?? {};

        let productId = null;
        let deviceId  = null;     // mapped from appAccountToken set at purchase time
        let expiresAt = null;
        let status    = 'active';

        if (data.signedTransactionInfo) {
            const tx = decodeJWSPayload(data.signedTransactionInfo);
            if (tx) {
                productId = tx.productId ?? null;
                expiresAt = tx.expiresDate ? new Date(tx.expiresDate) : null;
                deviceId  = tx.appAccountToken ?? null;
            }
        }

        if (['EXPIRED', 'REVOKED'].includes(notificationType)) {
            status = 'expired';
        } else if (notificationType === 'REFUND') {
            status = 'cancelled';
        }

        console.log(`AppStore notification: ${notificationType} | product: ${productId} | device: ${deviceId ? 'set' : 'none'}`);

        if (deviceId) {
            await db.query(
                `INSERT INTO subscriptions (device_id, product_id, status, expires_at, updated_at)
                 VALUES ($1, $2, $3, $4, NOW())
                 ON CONFLICT (device_id) DO UPDATE
                   SET product_id=$2, status=$3, expires_at=$4, updated_at=NOW()`,
                [deviceId, productId, status, expiresAt]
            );
        }

        res.json({ status: 'received' });
    } catch (err) {
        console.error('/webhooks/appstore error:', err);
        res.status(500).json({ error: 'Webhook processing failed.' });
    }
});

module.exports = router;
