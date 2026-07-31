# LunaGuide — Backend review & javítások (v1.1)

Átnéztem a teljes projektet (iOS app + meglévő `LunaGuideBackend`). A backend
nagyrészt kész volt; az alábbi hibákat és inkonzisztenciákat javítottam, majd
in-memory Postgres ellen **30 integrációs teszttel** igazoltam a működést.

## 🔴 Kritikus

### 1. Bevásárlólista contract — garantált crash
- **Probléma:** az iOS `SharedGroceryItem` `snake_case` kulcsokat vár
  (`is_checked`, `added_by`, `created_at`), a backend `camelCase`-t adott
  (`isChecked`, `addedBy`) és a `created_at`-ot egyáltalán nem küldte —
  miközben az a Swift modellben nem opcionális. → minden grocery hívás
  `decodingFailed`.
- **Javítás:** a `routes/grocery.js` mostantól pontosan
  `{ id, name, added_by, is_checked, created_at }` formát ad vissza, a
  `created_at` szerepel a `SELECT`/`RETURNING`-ben. **Az iOS-t nem kell
  módosítani.**

### 2. Grocery + partner végpontok jogosultsága
- **Probléma:** a `/grocery/:pairId` műveletek csak JWT-t ellenőriztek, azt
  nem, hogy a kérő tagja-e a párnak. Bárki olvashatta/törölhette más listáját
  a `pairId` ismeretében.
- **Javítás:** új `verifyPairMembership` middleware (`middleware/auth.js`),
  ráhúzva minden grocery + partner végpontra. Teszt igazolja: idegen eszköz
  **403**-at kap.

## 🟠 Közepes

### 3. `/referral/stats/:deviceId` adatszivárgás
- **Probléma:** a path paraméterből vette az eszköz ID-t → bárki lekérhette más
  statisztikáját.
- **Javítás:** új `GET /referral/stats` a tokenből; a régi
  `/stats/:deviceId` alias megmaradt, de mindig a **hívó saját** adatát adja
  (nincs törés az iOS-en, nincs szivárgás).

### 4. Előfizetés: write-only tábla, nincs olvasás
- **Probléma:** a `subscriptions` táblát csak a webhook írta (és az sem, mert az
  `appAccountToken` sosem volt beállítva); olvasó végpont nem létezett.
- **Javítás:** új `GET /subscription/status`. A webhook `appAccountToken →
  device_id` map dokumentálva; lásd az opcionális iOS patch-et alább.
  (Az app fő igazsága továbbra is a lokális StoreKit — ez kiegészítés.)

### 5. Meghívó kód ütközés → 500
- **Javítás:** `routes/partner.js` ütközés-biztos generátor, retry a `23505`
  unique-violationre, félreérthetetlen ábécé (nincs 0/O, 1/I).

### 6. Referral reward inkonzisztencia
- **Probléma:** kód fixen `+7`, az env `REFERRAL_REWARD_DAYS` sosem olvasva.
- **Javítás:** `REFERRAL_REWARD_DAYS` (alap 7) az `UPDATE`-ben és a válaszban is.

## 🟡 Hardening
- CORS konfigurálható (`ALLOWED_ORIGINS`, alap `*` natív kliensnek).
- `app.set('trust proxy', 1)` — helyes `req.ip` a Railway proxy mögött (rate limit).
- `express.json()` dupla felcsatolás megszüntetve; központi 404 + error handler.
- AI route 503-at ad, ha nincs `OPENAI_API_KEY`; rendszerprompt kiegészítve
  „nem vagyok orvos” védőmondattal.
- Webhook: aláírás-ellenőrzés hiánya explicit dokumentálva (production TODO).

## Struktúra
A monolit `index.js` szétbontva karbantartható modulokra:
```
LunaGuideBackend/
├── index.js            # bootstrap + route mount
├── lib/db.js           # közös PG pool
├── middleware/
│   ├── auth.js         # verifyToken, verifyAppSecret, verifyPairMembership ★új
│   └── rateLimit.js
├── routes/             # auth, partner, ai, referral, grocery, community,
│   │                   # subscription ★új, webhooks
├── db/schema.sql       # + grocery index
├── test.integration.js # ★új — 30 teszt pg-mem ellen
├── .env.example        # + REFERRAL_REWARD_DAYS, ALLOWED_ORIGINS
└── BACKEND_SETUP.md
```

## Opcionális iOS patch — előfizetés szerver-szinkronhoz
Csak ha a `/subscription/status` / webhook utat használni akarod. A
`SubscriptionManager.purchase`-ben add meg az `appAccountToken`-t, hogy a
webhook eszközhöz tudja kötni a tranzakciót:

```swift
import StoreKit

// TokenManager.shared.deviceId egy UUID string
let token = UUID(uuidString: TokenManager.shared.deviceId)
let result = try await product.purchase(
    options: token.map { [.appAccountToken($0)] } ?? []
)
```

Enélkül is minden működik — a Pro állapotot a StoreKit
`Transaction.currentEntitlements` adja lokálisan.

## Tesztek
```bash
cd LunaGuideBackend && npm install && node test.integration.js
# → 30 passed, 0 failed
```
A community `/insights` aggregáció `CROSS JOIN LATERAL UNNEST`-et használ, amit a
pg-mem emulátor nem támogat (valid Postgres, Railway-en megy). A teszt ezt
gracefully kihagyja, az adat leérését és a bucket-logikát közvetlen lekérdezéssel
ellenőrzi.

## Nyitott teendő (a memóriából)
- `privacy@lunaguide.app` email cím létrehozása — szerepel a Privacy Policy-ban
  (Zoho Mail ingyenes, vagy forward a saját emailedre).
