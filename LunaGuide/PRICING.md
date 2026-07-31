# Luna Guide — Pricing Strategy

## Tier structure

### Free (entry layer)
- Cycle tracking
- Basic daily insight
- AI insight preview (severity-gated, blurred reasoning)
- 7 days of history
- Onboarding value (no login required)

**Goal:** habit build

### Pro — $7.99 / month or $59.99 / year
- 🧠 AI Coach (full GPT, in user's language)
- 🍏 HealthKit fusion insights (sleep + heart rate)
- 📊 Full charts + trend analysis (unlimited history)
- 📄 Doctor-ready PDF export
- 🔮 Cycle prediction engine v2 + memory-based personalization
- 💬 Unlimited chat

**Annual highlighted as "BEST VALUE"** — hides the monthly equivalent ($4.99/mo) which makes the lifetime LTV jump from ~$24 (3-month avg churn) to $60.

### Premium tier (later, optional) — $12.99 / month
- Advanced memory AI (long-term pattern reports)
- Personalized monthly health reports
- Priority AI responses (separate API tier)
- Deeper analytics

## Conversion funnel

1. **Onboarding value** — first 60 seconds, no paywall, "aha moment"
2. **Insight preview** — Pro insights shown blurred / severity-locked
3. **Coach teaser** — Coach tab fully visible but locked behind soft paywall
4. **Unlock moment paywall** — triggered when `FeatureGate.shouldShowUnlockMoment(for:)` returns true (severity ≥ 2 insight). This is the highest-converting trigger.
5. **7-day free trial** — App Store native trial through StoreKit 2

## Paywall copy (Apple-safe, conversion-tuned)

❌ Avoid: "Upgrade to Pro" / "Buy now"
✅ Use:
- Headline: **"Understand your body on a deeper level"**
- Sub: **"AI insights, predictions & health coaching"**
- CTA: **"Start 7-day free trial"**
- Footer: **"$7.99/month • Cancel anytime"**

## KPI targets

| Metric | Target | Stretch |
|---|---|---|
| Free → Paid conversion | 3–7% | >7% |
| Trial → Paid | >40% | >55% |
| D7 retention | 25% | 40% |
| D30 retention | 15% | 25% |
| Monthly churn | <8% | <5% |

## Realistic revenue projection

| Users | Conversion | Monthly revenue (mostly monthly plan) |
|---|---|---|
| 1,000 | 5% | ~$400 |
| 5,000 | 6% | ~$2,400 |
| 10,000 | 7% | ~$5,600 |
| 20,000 | 8% | ~$12,700 |

When the annual plan starts dominating (~50% of subscribers after month 6), MRR equivalent rises ~30% because of lower churn.
