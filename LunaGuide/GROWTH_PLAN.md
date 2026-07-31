# Luna Guide — 30-Day Growth Plan (First 1000 Users)

## Positioning (most important — get this right first)

❌ Don't say: "period tracker", "menstruation app", "cycle tracker"
✅ Do say: **"AI Health Companion for Cycle Intelligence"**, **"Understand your body with AI"**

This shifts the App Store algorithm from "competing with Flo (4M+ reviews)" to "AI health" — a far less saturated bucket.

## App Store ASO

- **Title:** Luna Guide – AI Cycle & Health Coach
- **Subtitle:** Understand your cycle, mood & body with AI
- **Keywords:** cycle tracker, period tracker, AI health, women's health, ovulation tracker, fertility tracker, AI coach, health journal

## Screenshot order (psychology-driven)

1. 🧠 "Your body, explained by AI" — AIInsightCardView
2. 💬 "Talk to your health coach" — Coach chat
3. 🍏 "Powered by HealthKit data" — fusion insight
4. 📊 "Cycle predictions" — InsightCardView with confidence
5. 📄 "Doctor-ready reports" — Export view
6. 💎 "Premium insights" — soft paywall

## Week-by-week

### Week 1 — Launch prep
- Day 1–2: App Store listing finalized, all 6 screenshots, description
- Day 3–4: TikTok account `@lunaguide.app` set up; build-story posts
- Day 5–7: Daily 2 TikToks, themes:
  - "Why am I tired?"
  - "AI explains my period"
  - "What my cycle looks like"

### Week 2 — First traffic
- Daily: 2 TikTok videos + 1 Instagram Reel
- Target: 100–300 downloads
- Track via `AnalyticsManager` — `app_open` event with timestamp; reconcile against App Store Connect numbers

### Week 3 — Optimization
- Look at retention via `RetentionManager.daysSinceLastActive()`
- Look at onboarding completion rate via `onboarding_completed` event
- If D1 retention < 40% → onboarding rewrite
- If D7 retention < 20% → push notification timing tuning

### Week 4 — Scale test
- Micro-influencer outreach (women's health / cycle tracking creators)
- Reddit posts: r/TwoXChromosomes, r/Periods, r/WomensHealth
- Niche Facebook groups
- Target: 500–1000 users total

## Retention targets

| Metric | Goal |
|---|---|
| D1 | 40% |
| D7 | 25% |
| D30 | 15% |

## Daily push hook

❌ "Reminder"
✅ **"Your body update is ready 🧠"**

This is implemented in `PushContextEngine.generateMessage(...)`.

## Virality / Referral

`ReferralManager.generateCode()` already produces invite codes shown in `ProfileView`. Next step: server-side validation + "Invite 1 friend → unlock 3 days of AI Coach" reward (requires backend, not implemented yet).

## TikTok video concepts (proven)

1. **"I built an AI that explains my period better than Google"** — shows the Coach answering "Why am I tired?"
2. **"Why am I tired? My app actually knows"** — POV scroll showing the AI insight card
3. **"This AI tracks my cycle better than I can"** — predictions screen with confidence score
4. **"I asked my health app a question in Japanese and it answered perfectly"** — language switch demo (uses our cultural prompt layer)

The 4th one is the unique differentiator no competitor has.
