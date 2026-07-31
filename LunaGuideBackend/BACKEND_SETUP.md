# LunaGuide Backend — Railway Deployment Guide

## Áttekintés

Node.js + Express + PostgreSQL backend.  
Hostolás: [Railway](https://railway.app) (ingyenes tier elegendő a kezdéshez).

---

## 1. Railway projekt létrehozása

1. Menj a [railway.app](https://railway.app) oldalra → **New Project**
2. Válaszd: **Deploy from GitHub repo** → válaszd ki ezt a repo-t
3. **Fontos:** A service beállításaiban állítsd be a gyökérkönyvtárat:  
   **Settings → Source → Root Directory: `LunaGuideBackend`**
4. Railway automatikusan felismeri a `railway.json` konfigurációt és futtatja az `npm install`-t

---

## 2. PostgreSQL adatbázis hozzáadása

1. A projektben kattints: **+ New** → **Database** → **Add PostgreSQL**
2. Railway automatikusan injektálja a `DATABASE_URL` változót

---

## 3. Környezeti változók beállítása

Railway dashboardon: **Variables** → Add the following:

```
JWT_SECRET=<64 bájt hex, generálj egyet: node -e "console.log(require('crypto').randomBytes(64).toString('hex'))">
APP_SECRET=<ugyanazt másold be a LunaConfig.swift appSecret mezőjébe>
OPENAI_API_KEY=sk-...
NODE_ENV=production
```

> `DATABASE_URL` és `PORT` automatikusan be van állítva Railway által — ne add hozzá manuálisan.

---

## 4. iOS app frissítése

A Railway deployment után megkapod az URL-t (pl. `https://lunaguide-backend-production.up.railway.app`).

Nyisd meg a `LunaGuide/App/LunaConfig.swift` fájlt és frissítsd:

```swift
static let backendURL = "https://lunaguide-backend-production.up.railway.app"
static let appSecret  = "<ugyanaz mint az APP_SECRET>"
```

---

## 5. Adatbázis séma inicializálása

Az app első induláskor a `initDB()` függvény automatikusan futtatja a `db/schema.sql`-t.

Ha manuálisan szeretnéd futtatni:
1. Railway dashboard → PostgreSQL service → **Query**
2. Illeszd be a `db/schema.sql` tartalmát → **Run**

---

## 6. App Store Server Notifications (opcionális)

Az előfizetés-állapot szinkronizáláshoz:

1. App Store Connect → My Apps → Luna Guide → **App Information**
2. **App Store Server Notifications** → Production URL:
   ```
   https://<railway-url>/webhooks/appstore
   ```

---

## 7. Deployment ellenőrzése

```bash
curl https://<railway-url>/health
# Válasz: {"status":"ok","ts":"..."}
```

---

## API végpontok összefoglalója

| Metódus | Végpont | Auth | Leírás |
|---------|---------|------|--------|
| POST | `/auth/register` | X-App-Secret | Eszköz regisztráció, JWT token |
| POST | `/partner/create` | JWT | Partner pár létrehozása |
| POST | `/partner/join` | JWT | Partner meghívó beváltása |
| POST | `/partner/snapshot` | JWT | Ciklus-állapot megosztása |
| GET  | `/partner/snapshot/:pairId` | JWT | Partner állapot lekérése |
| DELETE | `/partner/disconnect` | JWT | Partner kapcsolat törlése |
| POST | `/ai/chat` | JWT | AI Coach üzenet (OpenAI proxy) |
| POST | `/referral/register` | JWT | Meghívó kód regisztrálása |
| POST | `/referral/redeem` | JWT | Meghívó kód beváltása |
| GET  | `/referral/stats/:deviceId` | JWT | Meghívó statisztikák |
| GET  | `/grocery/:pairId` | JWT | Bevásárlólista lekérése |
| POST | `/grocery/:pairId/add` | JWT | Tétel hozzáadása |
| PATCH | `/grocery/:pairId/check/:itemId` | JWT | Tétel kipipálása |
| DELETE | `/grocery/:pairId/item/:itemId` | JWT | Tétel törlése |
| DELETE | `/grocery/:pairId/clear-checked` | JWT | Kipipált tételek törlése |
| POST | `/community/submit` | JWT | Közösségi hozzájárulás küldése |
| GET  | `/community/insights` | JWT | Aggregált közösségi adatok |
| POST | `/webhooks/appstore` | — | App Store Server Notification |
| GET  | `/health` | — | Egészség ellenőrzés |

---

## Rate limiting

| Limiter | Korlát |
|---------|--------|
| Általános | 120 req/perc/eszköz |
| AI Chat | 20 req/perc/eszköz |
| Regisztráció | 5 req/10 perc/IP |

---

## Lokális fejlesztés

```bash
cd LunaGuideBackend
cp .env.example .env      # töltsd ki az értékeket
npm install
npm run dev               # node --watch index.js
```

PostgreSQL-hez lokálisan használhatod a Railway adatbázis connection string-jét is (Railway → PostgreSQL → Connect).
