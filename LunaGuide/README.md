# Luna Guide — iOS (SwiftUI)

100% SwiftUI AI-powered women's health companion: cycle tracking + AI Coach (GPT-4o-mini, multilingual) + HealthKit fusion + memory-based personalization + StoreKit 2 subscription. Built solo for App Store launch.

> **Status:** Feature-complete v4. Ready for App Store submission after the 4 manual Xcode steps below.

---

## 📁 Mappastruktúra

```
LunaGuide/
├── LunaGuideApp.swift                    ← entry point
├── App/
│   ├── MainTabView.swift                 ← 5 tabos navigáció (Home / Coach / Insights / Lifestyle / Profile)
│   ├── AppInitializer.swift
│   ├── AppRouter.swift                   ← onboarding routing
│   ├── RootView.swift                    ← Onboarding ↔ Main switch
│   └── LunaTheme.swift                   ← brand színek
├── Persistence/
│   └── PersistenceController.swift
├── Models/
│   ├── DietType.swift
│   ├── CyclePrediction.swift
│   ├── SymptomDataPoint.swift
│   ├── RecipeDTO.swift
│   ├── SpoonacularDTO.swift
│   ├── InsightExplanation.swift          ← AI explanation
│   ├── UserPattern.swift                 ← short-term pattern
│   ├── HealthInsight.swift               ← HealthKit fusion result
│   ├── CoachMessage.swift                ← chat
│   ├── AppLanguage.swift                 ← 12 nyelv + cultural system prompts
│   └── AdvancedUserMemory.swift          ← v3 long-term memory
├── Services/
│   ├── CycleCalculator.swift
│   ├── CyclePredictionEngine.swift       ← v1 (átlag + variancia)
│   ├── PredictionEngine.swift            ← v2 (memory-based pattern detection)
│   ├── ChartDataService.swift
│   ├── NutritionService.swift
│   ├── GroceryService.swift
│   ├── RecipeSeeder.swift
│   ├── RecipeAPIService.swift
│   ├── RecipeSyncManager.swift
│   ├── SpoonacularService.swift
│   ├── NotificationManager.swift
│   ├── CycleNotificationService.swift
│   ├── LifestyleNotificationService.swift
│   ├── PushManager.swift
│   ├── SmartPushEngine.swift
│   ├── PushContextEngine.swift
│   ├── ChurnPushService.swift
│   ├── LanguageManager.swift             ← in-app nyelvváltó
│   ├── SubscriptionManager.swift         ← StoreKit 2
│   ├── FeatureGate.swift                 ← Pro gates + 7-day free history limit + unlock-moment trigger
│   ├── PDFExportService.swift
│   ├── InsightEngine.swift               ← memory-aware
│   ├── UserPatternEngine.swift
│   ├── HealthKitManager.swift
│   ├── HealthFusionEngine.swift
│   ├── AICoachEngine.swift               ← rule-based fallback
│   ├── AICoachService.swift              ← GPT, language-aware, Pro-gated
│   ├── OpenAIService.swift               ← system-prompt override támogatás
│   ├── AIContextBuilder.swift            ← injektálja a memory pattern summary-t
│   ├── MemoryEngine.swift                ← v3
│   ├── MemoryStorage.swift               ← UserDefaults persistence
│   ├── AnalyticsManager.swift
│   ├── AnalyticsEvents.swift
│   ├── RetentionManager.swift
│   ├── ChurnDetector.swift
│   ├── ReferralManager.swift
│   └── Haptics.swift
├── ViewModels/
│   ├── CycleViewModel.swift
│   ├── SymptomLoggerViewModel.swift      ← MemoryEngine-be ír mentéskor
│   ├── CalendarViewModel.swift
│   ├── FilteredRecipeViewModel.swift
│   ├── PredictionViewModel.swift
│   └── InsightViewModel.swift            ← memory-t passzol az engine-nek
├── Views/
│   ├── Home/                             ← Dashboard, AI insight card, soft paywall teaser
│   ├── Cycle/                            ← Calendar + history + add
│   ├── Symptoms/                         ← Logger + 3 chart + összesítő
│   ├── Lifestyle/                        ← Diet, recept lista/detail, grocery
│   ├── Coach/                            ← AI chat (Pro-gated, 12 nyelvű greeting)
│   ├── SOS/
│   ├── Profile/                          ← Profile, settings (language picker), export, paywall link
│   ├── Paywall/
│   ├── Onboarding/
│   └── Common/                           ← reusable view modifiers, haptic card
├── Resources/Localization/               ← 12 nyelv .strings fájlja
├── PRICING.md                            ← pricing strategy
├── PITCH_DECK.md                         ← investor deck content
└── GROWTH_PLAN.md                        ← 30 napos launch terv
```

---

## 🚀 Setup checklist (Xcode)

### 1. Új Xcode projekt
- File → New → Project → iOS → App
- Product Name: `LunaGuide`
- Interface: **SwiftUI**, Language: **Swift**, Storage: **None**
- Töröld az auto-generált `ContentView.swift`-et és a sablon `<projektnév>App.swift`-et

### 2. Húzd be a fájlokat
A teljes `LunaGuide/` mappastruktúrát húzd a projekt navigátorba. „Copy items if needed" **ON**, „Create groups" kiválasztva.

### 3. CoreData modell létrehozása ⚠️ KÉZZEL

A kód `Cycle`, `Symptom`, `UserProfile`, `Recipe` entitásokra hivatkozik. E nélkül **nem fordul**.

**File → New → File → Data Model**, név: `LunaGuideModel.xcdatamodeld`

Minden entitásnál: **Codegen = Class Definition**.

#### `Cycle`
| Attribute | Type | Optional |
|---|---|---|
| `id` | UUID | YES |
| `startDate` | Date | YES |
| `endDate` | Date | YES |
| `length` | Integer 16 | NO (Default 28) |
| `notes` | String | YES |

#### `Symptom`
| Attribute | Type | Optional |
|---|---|---|
| `id` | UUID | YES |
| `date` | Date | YES |
| `mood` | Integer 16 | NO (Default 3) |
| `energy` | Integer 16 | NO (Default 3) |
| `cramps` | Integer 16 | NO (Default 0) |
| `bloating` | Integer 16 | NO (Default 0) |
| `skin` | Integer 16 | NO (Default 0) |
| `notes` | String | YES |
| `phase` | String | YES |

#### `UserProfile`
| Attribute | Type | Optional |
|---|---|---|
| `id` | UUID | YES |
| `birthDate` | Date | YES |
| `cycleLength` | Integer 16 | NO (Default 28) |
| `periodLength` | Integer 16 | NO (Default 5) |
| `goal` | String | YES |
| `dietType` | String | NO (Default "omnivore") |

#### `Recipe`
| Attribute | Type | Optional |
|---|---|---|
| `id` | UUID | YES |
| `name` | String | YES |
| `dietType` | String | YES |
| `phase` | String | YES |
| `ingredients` | String | YES |
| `instructions` | String | YES |
| `isFavorite` | Boolean | NO (Default NO) |
| `source` | String | YES |

#### Relationships (opcionális)
- `Cycle.symptoms` → To Many → `Symptom` (inverse: `Symptom.cycle`)
- `UserProfile.cycles` → To Many → `Cycle` (inverse: `Cycle.user`)

### 4. Capabilities

Project target → **Signing & Capabilities → + Capability**:
- **Push Notifications**
- **In-App Purchase**
- **HealthKit**

### 5. Info.plist kötelező kulcsok

```
NSLocationWhenInUseUsageDescription
"Luna Guide uses your location to find nearby pharmacies in SOS mode."

NSHealthShareUsageDescription
"Luna Guide reads sleep and heart rate from HealthKit to provide personalized cycle and wellness insights."

NSHealthUpdateUsageDescription
"Luna Guide uses health data to improve cycle predictions."

NSUserTrackingUsageDescription
"Luna Guide does not track you across apps or websites."
```

### 6. Lokalizáció hozzáadása

Project → **Info → Localizations** → `+` → add:
`Hungarian, German, Spanish, French, Italian, Portuguese, Polish, Dutch, Japanese, Korean, Chinese (Simplified)`

A `Resources/Localization/<lang>.lproj/Localizable.strings` fájlokat húzd be ennek megfelelően.

### 7. API kulcsok

#### Spoonacular (recipes)
`Services/SpoonacularService.swift`:
```swift
static let apiKey = "YOUR_API_KEY"
```
Regisztráció: https://spoonacular.com/food-api

#### OpenAI (AI Coach)
`Services/OpenAIService.swift`:
```swift
private let apiKey = "YOUR_API_KEY"
```

⚠️ **PRODUCTION:** Don't ship the OpenAI key in the binary. Route through your own backend (proxy server) so the key stays server-side. The current implementation is for **development only**.

### 8. StoreKit Configuration (Pro teszteléshez)

- File → New → File → **StoreKit Configuration File** → `Products.storekit`
- Add subscription products:
  - `luna_pro_monthly`
  - `luna_pro_yearly`
- Edit Scheme → Run → Options → StoreKit Configuration: `Products.storekit`

---

## 🧠 Mit tud most az app

| Modul | Free | Pro 💎 |
|---|---|---|
| Ciklus naptár + history | 7 nap (`FeatureGate.freeHistoryDayLimit`) | unlimited |
| Tünet napló | ✅ | ✅ |
| AI Insight Explanation ("Why low energy?") | severity 1 only | full severity 2-3 |
| Memory-based personalization ("3rd time this cycle") | 🔒 | ✅ |
| Étrend választó (Omnivore/Veg/Vegan) | ✅ | ✅ |
| Receptek (offline + Spoonacular) | ✅ | ✅ |
| SOS térkép | ✅ | ✅ |
| Notifications | basic | smart context-aware |
| 12-language UI | ✅ | ✅ |
| 🧠 AI Coach (GPT-4o-mini) | preview teaser | full chat in 12 languages |
| 🧠 Cycle Prediction v1 | 🔒 | ✅ |
| 🧠 Cycle Prediction v2 (memory) | 🔒 | ✅ |
| 🍏 HealthKit fusion | 🔒 (data read, but insight blurred) | ✅ |
| 📊 Symptom charts | 🔒 | ✅ |
| 📄 Doctor PDF Export | 🔒 | ✅ |

---

## 🌍 Languages supported

`AppLanguage` enum drives both UI localization (via `Localizable.strings` lookup) and AI Coach cultural tone (via `coachSystemPrompt`):

🇬🇧 English · 🇭🇺 Magyar · 🇩🇪 Deutsch · 🇪🇸 Español · 🇫🇷 Français · 🇮🇹 Italiano · 🇵🇹 Português · 🇵🇱 Polski · 🇳🇱 Nederlands · 🇯🇵 日本語 · 🇰🇷 한국어 · 🇨🇳 中文

System detects the device language via `Locale.current.language.languageCode?.identifier`. Manual override via Settings → Language.

> **Limitation:** SwiftUI doesn't reload `Localizable.strings` at runtime without app restart. The Settings picker shows a "Restart to apply" hint after change. **AI Coach language however updates immediately** — that part isn't tied to bundle reload.

---

## 🧪 Patterns the app learns over time (Memory v3)

Stored in `UserDefaults` under key `"user_memory"` as JSON-encoded `AdvancedUserMemory`:
- Mood history (last 365 days)
- Energy history (last 365 days)
- Symptom history (only when ≥1 intensity)
- Sleep history (when HealthKit returns data)
- Cycle phases visited

`PredictionEngine` uses these to detect:
- "3 of last 5 days had low energy" → recurring pattern flag
- "3 of last 5 days had low mood" → mood dip pattern
- Average sleep over last 7 days
- Most common symptom

These are then injected into the GPT system context via `AIContextBuilder.build(...)` so the AI Coach can say things like *"This is the 3rd time this cycle you've reported low energy in your luteal phase."*

Reset available in Settings → Memory → "Reset learned patterns".

---

## 💎 Free → Pro conversion strategy

See `PRICING.md` for the full doc. Key triggers wired into the app:

1. **Severity-based unlock moments** — `FeatureGate.shouldShowUnlockMoment(for:)` returns true when an insight has severity ≥ 2 and user isn't Pro. Use this to show paywall *only when the data is interesting* — much higher conversion than a blanket onboarding paywall.
2. **Coach tab soft paywall** — full feature visible, "Start 7-day free trial" CTA, never blocks the rest of the app.
3. **Annual plan highlighted** — `luna_pro_yearly` should be marked "BEST VALUE" in PaywallView (TODO).

---

## 📊 Analytics events emitted

All printed to console via `AnalyticsManager.track(event:)` — wire to Firebase / Amplitude / Mixpanel in production:

- `app_open`
- `onboarding_completed`
- `coach_message_sent`
- `insight_viewed`
- `paywall_shown` (with optional `source` property)
- `subscription_started`

Plus retention tracking via `RetentionManager` and churn detection via `ChurnDetector` (triggers a win-back push if `daysSinceLastActive > 3`).

---

## ⚠️ Open items / next steps

These are **not bugs** — features that need server-side or product work:

1. **OpenAI proxy backend** — production must not ship the key in the binary
2. **Referral validation** — `ReferralManager.generateCode()` produces codes, but redemption logic needs a server
3. **Annual plan UI** — PaywallView shows monthly only; add yearly option with "BEST VALUE" badge
4. **Cycle phase detection in Coach** — currently hardcoded to "Luteal" in `AICoachView`; should bind to `CycleViewModel.currentPhase`
5. **Onboarding language picker** — currently auto-detects from `Locale.current`; for global launch, show language picker in step 1 of onboarding
6. **Localized push notifications** — `PushContextEngine` returns English strings; should switch on `LanguageManager.shared.current`
7. **HealthKit phase prediction** — current cycle prediction uses CoreData only; the next step is feeding HealthKit menstruation samples into `CyclePredictionEngine`

---

## 🐛 Mit javítottam menet közben

A korábbi chat copy-paste miatt sok helyen volt markdown-link artefakt (`[Color.green](http://Color.green)`, `[symptom.energy](http://symptom.energy)`, `[AIContextBuilder.build](http://AIContextBuilder.build)` stb.) — mind kitisztítva.

Egyéb javítások:
- `SubscriptionManager`, `FeatureGate`, `AICoachService` `@MainActor` annotációval (StoreKit 2 + Swift 6 concurrency)
- `LanguageManager` régi `exit(0)` hívása eltávolítva (App Store-ban tiltott); helyette „Restart to apply" hint, ÉS az AI Coach azonnal vált nyelvet
- `OnboardingView` utolsó lépésén `router.hasSeenOnboarding = true` (eredeti kód végtelen ciklusban maradt)
- `Cycle.startDate` optional kezelés (`if let startDate = cycle.startDate`)
- `OpenAIService` hibakezelés: catch-ben már a multilingual fallback szöveg
- `AdvancedUserMemory.trim(maxCount:)` — UserDefaults nem fagy be 5 év nyilvántartástól
- Soft paywall a Coach tabon — ha nem Pro, nem üres képernyő, hanem fizetésre csábító preview

---

## 🎨 Brand színek (Luna Style)

| | Hex | SwiftUI |
|---|---|---|
| Mélykék | `#0A1F44` | `LunaTheme.deepBlue` |
| Ezüst | `#C0C7D1` | `LunaTheme.silver` |
| Lila akcent | `#6A5ACD` | `LunaTheme.purpleAccent` |
| Sötét háttér | `#0F172A` | `LunaTheme.darkBackground` |

---

## 📦 Egyéb dokumentumok ebben a csomagban

- `PRICING.md` — tier struktúra, conversion funnel, KPI-célok, revenue projection
- `PITCH_DECK.md` — 11 slide tartalom, market, vision, ask
- `GROWTH_PLAN.md` — 30 napos napi bontású launch terv, ASO, TikTok témák, retention célok

Sok sikert! 🌙
