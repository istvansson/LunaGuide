const express = require('express');
const db = require('../lib/db');
const { verifyToken } = require('../middleware/auth');

const router = express.Router();

// Map a raw cycle length to a coarse bucket so individuals can't be identified.
const CYCLE_BUCKET_THRESHOLDS = [
    { max: 23, bucket: 21 },
    { max: 26, bucket: 25 },
    { max: 30, bucket: 28 },
    { max: 33, bucket: 32 },
];

function getCycleBucket(rawLength) {
    const n = parseInt(rawLength, 10) || 28;
    const found = CYCLE_BUCKET_THRESHOLDS.find(t => n <= t.max);
    return found ? found.bucket : 35;
}

const CATEGORY_LABELS = {
    rest:             'Rest & Sleep',
    movement:         'Light Movement',
    nutrition:        'Nutrition',
    heat_therapy:     'Heat Therapy',
    mindfulness:      'Mindfulness',
    supplements:      'Supplements',
    social:           'Social Connection',
    reduced_caffeine: 'Less Caffeine',
    hydration:        'Hydration',
    journaling:       'Journaling',
};

// POST /community/submit
// Body: { phase, cycleLength, categories: string[], note? }
router.post('/submit', verifyToken, async (req, res) => {
    const { phase, cycleLength, categories, note } = req.body;

    if (!phase || !Array.isArray(categories) || categories.length === 0) {
        return res.status(400).json({ error: 'phase and categories[] required.' });
    }

    // Whitelist categories to reject arbitrary strings.
    const validCats = categories.filter(c =>
        Object.prototype.hasOwnProperty.call(CATEGORY_LABELS, c));
    if (validCats.length === 0) {
        return res.status(400).json({ error: 'No valid categories provided.' });
    }

    const bucket = getCycleBucket(cycleLength);
    const cleanNote = note && typeof note === 'string' ? note.slice(0, 500).trim() : null;

    try {
        await db.query(
            `INSERT INTO community_contributions (device_id, phase, cycle_bucket, categories, note)
             VALUES ($1, $2, $3, $4, $5)`,
            [req.deviceId, phase, bucket, validCats, cleanNote || null]
        );
        res.json({ status: 'ok' });
    } catch (err) {
        console.error('/community/submit:', err);
        res.status(500).json({ error: 'Could not save contribution.' });
    }
});

// GET /community/insights?phase=Menstrual&cycleLength=28
router.get('/insights', verifyToken, async (req, res) => {
    const { phase, cycleLength } = req.query;
    if (!phase) return res.status(400).json({ error: 'phase required.' });

    const bucket = getCycleBucket(cycleLength);

    try {
        const totalResult = await db.query(
            `SELECT COUNT(DISTINCT device_id)::int AS total
             FROM community_contributions
             WHERE phase = $1 AND cycle_bucket = $2
               AND created_at > NOW() - INTERVAL '90 days'`,
            [phase, bucket]
        );
        const total = totalResult.rows[0].total ?? 0;

        const catResult = await db.query(
            `SELECT cat, COUNT(*)::int AS cnt
             FROM community_contributions
             CROSS JOIN LATERAL UNNEST(categories) AS t(cat)
             WHERE phase = $1 AND cycle_bucket = $2
               AND created_at > NOW() - INTERVAL '90 days'
             GROUP BY cat
             ORDER BY cnt DESC`,
            [phase, bucket]
        );

        const categoryStats = catResult.rows.map(r => ({
            category:    r.cat,
            count:       r.cnt,
            percentage:  total > 0 ? Math.round(r.cnt / total * 100) : 0,
            displayName: CATEGORY_LABELS[r.cat] ?? r.cat,
        }));

        const highlightResult = await db.query(
            `SELECT c.note,
                    (SELECT COUNT(*)::int
                     FROM community_contributions c2
                     WHERE c2.phase = $1
                       AND c2.cycle_bucket = $2
                       AND DATE(c2.created_at) = DATE(c.created_at)) AS helpful_count
             FROM community_contributions c
             WHERE c.phase = $1
               AND c.cycle_bucket = $2
               AND c.note IS NOT NULL AND c.note <> ''
               AND c.created_at > NOW() - INTERVAL '30 days'
             ORDER BY c.created_at DESC
             LIMIT 5`,
            [phase, bucket]
        );

        const highlights = highlightResult.rows.map(r => ({
            note:         r.note,
            helpfulCount: r.helpful_count ?? 0,
        }));

        res.json({
            totalContributors: total,
            categoryStats,
            highlights,
            phase,
            cycleBucket: bucket,
        });
    } catch (err) {
        console.error('/community/insights:', err);
        res.status(500).json({ error: 'Could not fetch insights.' });
    }
});

module.exports = router;
