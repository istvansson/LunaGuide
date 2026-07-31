const jwt = require('jsonwebtoken');
const db  = require('../lib/db');

/**
 * Verifies the JWT Bearer token.
 * Attaches req.deviceId on success.
 */
function verifyToken(req, res, next) {
    const auth = req.headers.authorization;

    if (!auth || !auth.startsWith('Bearer ')) {
        return res.status(401).json({ error: 'Missing or invalid Authorization header.' });
    }

    const token = auth.slice(7);
    try {
        const payload = jwt.verify(token, process.env.JWT_SECRET);
        req.deviceId = payload.sub;
        next();
    } catch (err) {
        return res.status(401).json({ error: 'Token invalid or expired.' });
    }
}

/**
 * Verifies the X-App-Secret header.
 * Used only for /auth/register to prevent token farming.
 */
function verifyAppSecret(req, res, next) {
    const secret = req.headers['x-app-secret'];
    if (!secret || secret !== process.env.APP_SECRET) {
        return res.status(401).json({ error: 'Invalid app secret.' });
    }
    next();
}

/**
 * Ensures the authenticated device is a member of the partner pair it is
 * trying to access. Reads pairId from req.params.pairId or req.body.pairId.
 *
 * MUST run after verifyToken. Prevents one device from reading or mutating
 * another pair's grocery list / snapshot just by knowing the pairId.
 */
async function verifyPairMembership(req, res, next) {
    const pairId = req.params.pairId || req.body?.pairId;
    if (!pairId) {
        return res.status(400).json({ error: 'pairId required.' });
    }

    try {
        const result = await db.query(
            `SELECT 1 FROM partner_pairs
             WHERE pair_id = $1 AND (device_id_1 = $2 OR device_id_2 = $2)`,
            [pairId, req.deviceId]
        );
        if (result.rowCount === 0) {
            return res.status(403).json({ error: 'Not authorized for this pair.' });
        }
        req.pairId = pairId;
        next();
    } catch (err) {
        console.error('verifyPairMembership error:', err);
        res.status(500).json({ error: 'Authorization check failed.' });
    }
}

module.exports = { verifyToken, verifyAppSecret, verifyPairMembership };
