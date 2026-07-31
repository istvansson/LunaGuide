const rateLimit = require('express-rate-limit');

// NOTE: generalLimiter runs globally, BEFORE auth middleware sets req.deviceId,
// so it can only key by IP. (A true per-device limit would have to be applied
// inside authenticated routes, after verifyToken.) IP-based limiting is the
// correct, safe choice at this layer.

/** General API: 120 requests / minute / IP */
const generalLimiter = rateLimit({
    windowMs: 60 * 1000,
    max: 120,
    keyGenerator: (req) => req.ip,
    standardHeaders: true,
    legacyHeaders: false,
    message: { error: 'Too many requests. Please slow down.' }
});

/** Registration: 5 requests / 10 minutes / IP — prevents token farming */
const registerLimiter = rateLimit({
    windowMs: 10 * 60 * 1000,
    max: 5,
    keyGenerator: (req) => req.ip,
    standardHeaders: true,
    legacyHeaders: false,
    message: { error: 'Too many registration attempts. Try again later.' }
});

module.exports = { generalLimiter, registerLimiter };
