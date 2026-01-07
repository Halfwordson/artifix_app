# Release checklist (Post‑MVP QA & Release)

## 1) Versions & metadata
- [ ] Sätt version/ build i `pubspec.yaml` (ex: `version: 0.1.0+1`)
- [ ] Uppdatera ev. changelog (kort lista över förändringar)

## 2) Secrets & konfiguration
- [ ] Firebase Functions secrets satta: `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`
- [ ] `functions/index.js` har korrekt `PRICE_TO_MINUTES` mapping
- [ ] Stripe webhook pekar på `.../stripeWebhook` med rätt secret
- [ ] Starta appen med dart‑defines:
```bash
flutter run -d <device> \
  --dart-define=STRIPE_PRICE_10M=<price_id> \
  --dart-define=FUNC_CHECKOUT_URL=https://<region>-<project>.cloudfunctions.net/createCheckoutSession \
  --dart-define=FUNC_DECREMENT_CREDITS_URL=https://<region>-<project>.cloudfunctions.net/decrementCredits
```

## 3) Firebase
- [ ] Deployade functions: `createCheckoutSession`, `stripeWebhook`, `decrementCredits`
- [ ] Firestore‑regler och index är deployade (`firestore.rules`, `firestore.indexes.json`)

## 4) iOS körning (device)
- [ ] Öppna `ios/Runner.xcworkspace` → Target `Runner` → Signering (Team) och unikt Bundle ID
- [ ] Enhet i Developer Mode, ansluten med USB (syns i Xcode/`flutter devices`)
- [ ] Pods fungerar (vid behov: `cd ios && pod repo update && pod install && cd ..`)

## 5) QA‑scenarier (rökprov)
- [ ] Gäst: köp 10m (Stripe testkort `4242 4242 4242 4242`) → åter i app → kredit‑chip ökar
- [ ] Gäst: ring expert när kredit finns → avsluta samtal → rating → kredit minskar med avrundad minut
- [ ] Admin: ser call sessions i `/admin/call-sessions`, export till CSV
- [ ] Admin: CRUD på experter, `isOnline`‑toggle fungerar och är tydlig (label/tooltip)
- [ ] Gäst: ser endast `isOnline=true` experter i listan
- [ ] Expertansökan: `/expert-apply` kan skickas (ingen permission‑denied)

## 6) Navigering & UI
- [ ] Backknapp finns där förväntad (ex. `/admin/interests`)
- [ ] Tydliga empty states, status‑chip och större knappar där det behövs
- [ ] Kredit‑chip uppdateras realtid; “Synka kredit” fungerar (tvingar tokenrefresh)

## 7) Felsökning (snabb)
- [ ] 400 på checkout: saknade `uid` i body eller fel `--dart-define`
- [ ] Ingen kreditökning: webhook saknas/fel secret (kolla Stripe + Functions‑loggar)
- [ ] Permission‑denied vid ansökan: regler tillåter `expertApplications.create == true`
- [ ] `decrementCredits` 401: se till att användaren är inloggad (anonym sign‑in sker tidigt i `main`)

## 8) Releaseförberedelser
- [ ] Ikoner/splash (iOS/Android/Web) ser korrekta ut
- [ ] GDPR/Integritetspolicy‑länk (vid behov)
- [ ] Crashlytics/Analytics (valfritt post‑MVP)

## 9) Snabb data‑sanity
- [ ] Credits lagras på `users/{uid}/credits/default.minutes`
- [ ] Experter har `isOnline`, `createdAt` (index stöder sort/filter)
- [ ] CallSession har `endedAt`, `durationSec`, `ratingScore`, `ratingComment`

När allt ovan är bockat är appen redo för vidare QA eller publik testrelease.


