# Luna Watch App — Xcode Setup

## 1. Watch target hozzáadása a projekthez

1. Nyisd meg az `LunaGuide.xcodeproj`-ot Xcode-ban
2. **File → New → Target**
3. Válaszd: **watchOS → App**
4. Kitöltés:
   - Product Name: `LunaWatch`
   - Bundle ID: `com.sajátnév.lunaguide.watchapp`
   - Interface: **SwiftUI**
   - Watch App for iOS App: válaszd ki a meglévő `LunaGuide` target-et
5. Finish

Xcode automatikusan létrehoz egy alap `LunaWatch` mappát az auto-generált fájlokkal — **töröld ki** ezeket, mert a ZIP-ben kapod a teljes Watch oldalt.

## 2. Watch fájlok hozzáadása

A `LunaWatch/` mappa alól add hozzá ezeket a `LunaWatch` target-hez (jobb klikk → Add Files):

```
LunaWatch/
├── LunaWatchApp.swift
├── Models/
│   └── WatchContext.swift
├── Services/
│   └── WatchStore.swift
├── Views/
│   ├── WatchMainView.swift
│   ├── WatchGlanceView.swift
│   ├── WatchQuickLogView.swift
│   ├── WatchMindfulnessView.swift
│   └── WatchWorkoutView.swift
└── Complications/
    └── LunaComplication.swift
```

**Fontos:** ezek a fájlok CSAK a `LunaWatch` target-re legyenek pipálva, ne az iOS-re.

## 3. Complication külön target-ként

A `LunaComplication.swift` fájl egy widget extension-be tartozik:

1. **File → New → Target**
2. Válaszd: **watchOS → Widget Extension**
3. Name: `LunaComplication`
4. Embed in Application: `LunaWatch`
5. Pipa: **Include Configuration Intent** = NO

Húzd a `LunaComplication.swift`-et az új target-be, az auto-generált widget fájlokat töröld.

## 4. iOS oldali Watch fájlok

Az iOS app-on belül 3 új fájl van, ezek az iOS target-hez (LunaGuide) tartoznak:

```
LunaGuide/
├── Services/Watch/
│   ├── WatchAvailability.swift
│   ├── WatchConnectivityManager.swift
│   ├── QuickLogIngester.swift
│   └── WristTemperatureService.swift
└── Views/Common/
    └── WatchPromoCard.swift
```

A `WatchContext.swift` modellt **mindkét target-be** add hozzá — az iPhone küldi, a Watch fogadja, ezért közös kell.

## 5. Capabilities

A `LunaWatch` target-en:

1. **Signing & Capabilities → + Capability**
2. Add:
   - **HealthKit** (a hőmérséklet és HRV olvasáshoz)

Az iOS oldalon már megvan a HealthKit, nem kell újra.

## 6. Info.plist (Watch oldalon)

A `LunaWatch` Info.plist-be tedd be:

```
NSHealthShareUsageDescription
"Luna Watch reads wrist temperature and heart rate variability for accurate cycle predictions."
```

## 7. Build és teszt

1. Válassz: **Apple Watch szimulátor** (pl. Apple Watch Series 9 - 45mm)
2. **Product → Run** (`⌘R`)

Az első futtatáskor a szimulátorban mind az iPhone, mind a Watch megnyílik. A Watch app akkor frissül adattal, ha az iPhone app fut és a `CycleViewModel` legalább egyszer betöltötte az adatokat.

## 8. Mit tud a Watch app

| Funkció | Hol érhető el |
|---|---|
| Cycle nap + fázis | Glance view (1. tab) |
| Hangulat + energia napló | Quick Log view (2. tab) |
| Légzőgyakorlat | Mindfulness view (3. tab) |
| Edzés ajánlás fázis szerint | Workout view (4. tab) |
| Watch face complication | Watch face — szerkesztéskor "Luna Cycle" |
| Csukló hőmérséklet | Háttérben az iPhone app olvassa HealthKit-ből |

## 9. Kommunikáció a két app között

```
iPhone (CycleViewModel.updateCycleData)
   ↓ pushCycleContext(...)
WatchConnectivity (application context)
   ↓
Watch (WatchStore.applyContext)
   ↓
WatchContext frissül → minden Watch view automatikusan újrarajzol


Watch (WatchQuickLogView "Save" gomb)
   ↓ sendQuickLog(mood:, energy:)
WCSession.sendMessage
   ↓
iPhone (WatchConnectivityManager.handleQuickLog)
   ↓
QuickLogIngester.save → CoreData + MemoryEngine
```

## 10. Watch nélküli felhasználók

Az iOS app `Settings → Apple Watch` szekciójában automatikusan megjelenik egy promo kártya, ha nincs Watch párosítva. Ez nem agresszív — a többi funkció továbbra is működik telefonnal.

A `WatchAvailability.shared.watchReady` Bool bárhol megkérdezhető és megjeleníthető a "Watch only" badge.
