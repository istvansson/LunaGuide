# Luna Guide – Xcode Setup (lépésről lépésre)

Ez az útmutató végigvezet azon, hogyan hozd létre az Xcode projektet és add hozzá a fájlokat **helyesen**, hogy az app leforduljon hibamentesen.

---

## LÉPÉS 1 – Új Xcode projekt létrehozása

1. Nyisd meg az Xcode-ot
2. **File → New → Project**
3. Válaszd: **iOS → App**
4. Töltsd ki:
   - Product Name: `LunaGuide`
   - Team: a saját Apple Developer accountod
   - Organization Identifier: pl. `com.sajátnév.lunaguide`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Storage: **None** (CoreData-t kézzel adjuk hozzá)
   - **Pipáld ki a "Include Tests" jelölőt** — egyelőre nem kell
5. Mentsd el egy mappába, pl. `~/Developer/LunaGuide`

---

## LÉPÉS 2 – Az auto-generált fájlok törlése

Xcode 2 fájlt auto-generál, amelyeket **le kell cserélni**:

- `ContentView.swift` → **töröld** (jobb klikk → Delete → Move to Trash)
- `LunaGuideApp.swift` → **töröld** (ezt a ZIP-ből adjuk hozzá)

---

## LÉPÉS 3 – Mappastruktúra létrehozása Xcode-ban

A bal oldali Project Navigátorban hozd létre ezeket a **Group**-okat (jobb klikk a projekt nevén → New Group):

```
App
Persistence
Models
Services
ViewModels
Views
  → Views/Home
  → Views/Cycle
  → Views/Symptoms
  → Views/Lifestyle
  → Views/Coach
  → Views/SOS
  → Views/Profile
  → Views/Paywall
  → Views/Onboarding
  → Views/Common
  → Views/CycleTwin
  → Views/Partner
Resources
```

> **Tipp:** A Views group-on belül jobb klikkkel hozd létre az alcsoportokat (Home, Cycle, stb.)

---

## LÉPÉS 4 – Fájlok hozzáadása (SORREND FONTOS)

A ZIP tartalmának `LunaGuide/` mappájából adj hozzá fájlokat **ebben a sorrendben**.

Minden esetben: jobb klikk a megfelelő group-ra → **Add Files to "LunaGuide"** → keresd meg a fájlt → **"Copy items if needed" legyen bekapcsolva** → Add.

---

### 4.1 – Persistence (elsőként, mert minden más függ tőle)

Célja: `Persistence` group

```
PersistenceController.swift
```

---

### 4.2 – Models (az adatstruktúrák)

Célja: `Models` group

```
DietType.swift
CyclePrediction.swift
SymptomDataPoint.swift
RecipeDTO.swift
SpoonacularDTO.swift
InsightExplanation.swift
UserPattern.swift
HealthInsight.swift
CoachMessage.swift
AppLanguage.swift
AdvancedUserMemory.swift
```

---

### 4.3 – Services (a logikai réteg)

Célja: `Services` group

Az alábbi sorrendben add hozzá (a sorrendnek itt van jelentősége, mert néhány service másikat hív):

```
CycleCalculator.swift
CyclePredictionEngine.swift
PredictionEngine.swift
ChartDataService.swift
NutritionService.swift
GroceryService.swift
RecipeSeeder.swift
RecipeAPIService.swift
RecipeSyncManager.swift
SpoonacularService.swift
NotificationManager.swift
CycleNotificationService.swift
LifestyleNotificationService.swift
PushManager.swift
SmartPushEngine.swift
PushContextEngine.swift
ChurnPushService.swift
LanguageManager.swift
SubscriptionManager.swift
FeatureGate.swift
PDFExportService.swift
InsightEngine.swift
UserPatternEngine.swift
HealthKitManager.swift
HealthFusionEngine.swift
AICoachEngine.swift
OpenAIService.swift
AIContextBuilder.swift
AICoachService.swift
MemoryEngine.swift
MemoryStorage.swift
AnalyticsManager.swift
AnalyticsEvents.swift
RetentionManager.swift
ChurnDetector.swift
ReferralManager.swift
Haptics.swift
```

---

### 4.4 – ViewModels

Célja: `ViewModels` group

```
CycleViewModel.swift
CalendarViewModel.swift
SymptomLoggerViewModel.swift
FilteredRecipeViewModel.swift
PredictionViewModel.swift
InsightViewModel.swift
```

---

### 4.5 – Views (nézetek csoportonként)

#### Views/Common
```
ViewExtensions.swift
PressableCard.swift
```

#### Views/Home
```
LunaHeaderView.swift
QuickStatsRowView.swift
LifestylePreviewCard.swift
MiniChartsSection.swift
ReminderCardView.swift
InsightCardView.swift
AIInsightCardView.swift
PaywallPreviewCard.swift
UpgradeTeaserCard.swift
HomeDashboardView.swift
```

#### Views/Cycle
```
DayCellView.swift
AddCycleView.swift
CycleHistoryView.swift
CycleView.swift
CalendarView.swift
```

#### Views/Symptoms
```
SymptomQuickLogView.swift
SymptomLoggerView.swift
MoodChartView.swift
EnergyChartView.swift
CrampsChartView.swift
SymptomChartsView.swift
```

#### Views/Lifestyle
```
DietSelectionView.swift
RecipeDetailView.swift
RecipeListView.swift
GroceryListView.swift
LifestyleView.swift
```

#### Views/Coach
```
AICoachView.swift
```

#### Views/SOS
```
SOSView.swift
```

#### Views/Profile
```
ExportReportView.swift
SettingsView.swift
ProfileView.swift
```

#### Views/Paywall
```
PaywallView.swift
```

#### Views/Onboarding
```
OnboardingView.swift
```

#### Views/CycleTwin
```
CycleTwinHomeCard.swift
CycleTwinView.swift
```

#### Views/Partner
```
PartnerModeSettingsView.swift
PartnerView.swift
```

---

### 4.6 – App réteg

Célja: `App` group

```
LunaTheme.swift
AppRouter.swift
RootView.swift
AppInitializer.swift
MainTabView.swift
```

---

### 4.7 – Entry point (gyökérbe, nem group-ba)

Ezt a projekt gyökerébe add hozzá (a `LunaGuide` csoport alá, nem az `App` group alá):

```
LunaGuideApp.swift
```

---

### 4.8 – Lokalizációs fájlok

Célja: `Resources` group

A `Resources/Localization/` mappából add hozzá az összes `.strings` fájlt:

```
en.lproj/Localizable.strings
hu.lproj/Localizable.strings
de.lproj/Localizable.strings
es.lproj/Localizable.strings
fr.lproj/Localizable.strings
it.lproj/Localizable.strings
pt.lproj/Localizable.strings
pl.lproj/Localizable.strings
nl.lproj/Localizable.strings
ja.lproj/Localizable.strings
ko.lproj/Localizable.strings
zh-Hans.lproj/Localizable.strings
```

---

## LÉPÉS 5 – CoreData modell létrehozása (KÉZZEL, kötelező)

Ez a legfontosabb lépés. A projekt **nem fordul** nélküle.

1. Jobb klikk a projekt navigátorban → **New File**
2. Válaszd: **Data Model**
3. Neve legyen pontosan: `LunaGuideModel`
4. Mentsd a projekt gyökerébe

Ezután kattints a `LunaGuideModel.xcdatamodeld` fájlra és hozd létre a következő 4 entitást:

---

### Entity: `Cycle`
| Attribute | Type | Optional |
|---|---|---|
| id | UUID | ✅ igen |
| startDate | Date | ✅ igen |
| endDate | Date | ✅ igen |
| length | Integer 16 | ❌ nem – Default: 28 |
| notes | String | ✅ igen |

### Entity: `Symptom`
| Attribute | Type | Optional |
|---|---|---|
| id | UUID | ✅ igen |
| date | Date | ✅ igen |
| mood | Integer 16 | ❌ nem – Default: 3 |
| energy | Integer 16 | ❌ nem – Default: 3 |
| cramps | Integer 16 | ❌ nem – Default: 0 |
| bloating | Integer 16 | ❌ nem – Default: 0 |
| skin | Integer 16 | ❌ nem – Default: 0 |
| notes | String | ✅ igen |
| phase | String | ✅ igen |

### Entity: `UserProfile`
| Attribute | Type | Optional |
|---|---|---|
| id | UUID | ✅ igen |
| birthDate | Date | ✅ igen |
| cycleLength | Integer 16 | ❌ nem – Default: 28 |
| periodLength | Integer 16 | ❌ nem – Default: 5 |
| goal | String | ✅ igen |
| dietType | String | ❌ nem – Default: omnivore |

### Entity: `Recipe`
| Attribute | Type | Optional |
|---|---|---|
| id | UUID | ✅ igen |
| name | String | ✅ igen |
| dietType | String | ✅ igen |
| phase | String | ✅ igen |
| ingredients | String | ✅ igen |
| instructions | String | ✅ igen |
| isFavorite | Boolean | ❌ nem – Default: NO |
| source | String | ✅ igen |

---

### Codegen beállítás (MINDEN entitásnál kötelező)

Minden entitást kijelölve, a jobb oldali **Data Model Inspector**-ban:
- **Codegen:** `Class Definition`

Ez automatikusan generálja a Swift osztályokat — nem kell kézzel írni.

---

## LÉPÉS 6 – Capabilities hozzáadása

1. Kattints a bal oldali navigátorban a projekt nevére (kék ikon)
2. Válaszd a **Signing & Capabilities** tabot
3. Kattints a `+ Capability` gombra és add hozzá:
   - **HealthKit**
   - **Push Notifications**
   - **In-App Purchase**

---

## LÉPÉS 7 – Info.plist kulcsok

1. Kattints a projekt nevére → **Info** tab
2. Add hozzá a következő kulcsokat (`+` gombbal):

| Kulcs | Érték |
|---|---|
| NSLocationWhenInUseUsageDescription | Luna Guide uses your location to find nearby pharmacies in SOS mode. |
| NSHealthShareUsageDescription | Luna Guide reads sleep and heart rate to provide personalized cycle insights. |
| NSHealthUpdateUsageDescription | Luna Guide uses health data to improve cycle predictions. |
| NSUserTrackingUsageDescription | Luna Guide does not track you across apps or websites. |

---

## LÉPÉS 8 – Lokalizációk bekapcsolása

1. Kattints a projekt nevére → **Info** tab
2. Görgess a **Localizations** szekcióhoz
3. Kattints a `+` gombra és add hozzá egyenként:
   - Hungarian, German, Spanish, French, Italian, Portuguese, Polish, Dutch, Japanese, Korean, Chinese (Simplified)

---

## LÉPÉS 9 – API kulcsok (fejlesztési fázisra)

Keress rá a következő két helyre és cseréld ki a placeholder-t:

**Services/SpoonacularService.swift:**
```swift
static let apiKey = "IDE_JÖN_A_SPOONACULAR_API_KULCS"
```
Regisztráció: https://spoonacular.com/food-api (ingyenes tier)

**Services/OpenAIService.swift:**
```swift
private let apiKey = "IDE_JÖN_AZ_OPENAI_API_KULCS"
```
Regisztráció: https://platform.openai.com

> ⚠️ A kulcsokat ne commit-old Git-be és ne publikáld az App Store-ba. Éles release előtt saját proxy backend kell.

---

## LÉPÉS 10 – StoreKit Configuration (Pro tesztelés)

1. **File → New → File → StoreKit Configuration File**
2. Neve: `Products.storekit`
3. Kattints a `+` gombra és hozz létre 2 Auto-Renewable Subscription terméket:
   - Product ID: `luna_pro_monthly`
   - Product ID: `luna_pro_yearly`
4. **Edit Scheme → Run → Options → StoreKit Configuration:** válaszd a `Products.storekit`-et

---

## LÉPÉS 11 – Build és teszt

1. Válassz szimulátort (iPhone 16 Pro, iOS 17+)
2. **Product → Build** (`⌘B`) — ellenőrizd, hogy nincs compile error
3. **Product → Run** (`⌘R`)

Ha minden rendben van, az app elindul, megjelenik az onboarding, és az 5 tabos főképernyő.

---

## Leggyakoribb hibák és javítás

| Hiba | Ok | Megoldás |
|---|---|---|
| `Cannot find type 'Cycle' in scope` | CoreData modell hiányzik vagy rossz a neve | Ellenőrizd, hogy `LunaGuideModel.xcdatamodeld` létezik és az entitás neve pontosan `Cycle` |
| `Cannot find type 'Symptom' in scope` | Ugyanaz mint fent | Ugyanaz |
| `No such module 'Charts'` | iOS 16+ beépített modul, de rossz deployment target | Project → Deployment Target legyen iOS 16.0 vagy újabb |
| `'HealthKit' not found` | HealthKit Capability hiányzik | Signing & Capabilities → + Capability → HealthKit |
| `Ambiguous use of 'view'` | Két azonos nevű View struct | Ellenőrizd, hogy nem húztál be duplán valamit |
| Fekete képernyő induláskor | `LunaGuideApp.swift` nincs a gyökérben | Mozgasd ki az `App` group-ból a projekt gyökerébe |
