# Artifix App

Flutter-app för admin, handyman och gäst. Se `docs/MVP_ROADMAP.md` för aktuell plan.

## Snabbstart
```
flutter pub get
flutter run -d chrome
```

## Nyckelrutter
- Gäst: `/guest`, `/experts`, `/interest`, `/expert-apply`
- Handyman: `/handyman`
- Admin: `/bookings`, `/admin/interests`, `/admin/experts`, `/admin/call-sessions`

## Viktigt
- Firestore-regler finns i `firestore.rules`
- Index i `firestore.indexes.json`
 - Stripe (MVP):
   - Functions: `createCheckoutSession`, `stripeWebhook`, `decrementCredits`
   - Secrets: `STRIPE_SECRET_KEY`, `STRIPE_WEBHOOK_SECRET`
   - Starta appen med `--dart-define=STRIPE_PRICE_10M=price_xxx --dart-define=FUNC_CHECKOUT_URL=https://.../createCheckoutSession --dart-define=FUNC_DECREMENT_CREDITS_URL=https://.../decrementCredits`

### iOS – Kör på iPhone
1. Öppna `ios/Runner.xcworkspace` i Xcode → Target `Runner` → Signing & Capabilities: välj din Team och sätt unikt Bundle Identifier.
2. Anslut din iPhone via USB, godkänn “Trust This Computer” och aktivera Developer Mode på enheten.
3. Kör från terminalen med dina dart-defines:
```bash
flutter run -d <device_id> \
  --dart-define=STRIPE_PRICE_10M=price_xxx \
  --dart-define=FUNC_CHECKOUT_URL=https://<region>-<project>.cloudfunctions.net/createCheckoutSession \
  --dart-define=FUNC_DECREMENT_CREDITS_URL=https://<region>-<project>.cloudfunctions.net/decrementCredits
```
Tips: Om CocoaPods strular, kör `cd ios && pod repo update && pod install && cd ..`.

### Testa betalningar (MVP)
1) Sätt upp Stripe och Functions
- Skapa produkt/pris i Stripe (t.ex. 10 min), kopiera `price_id`.
- Sätt secrets och deploya:
```bash
cd functions
npm i
firebase functions:secrets:set STRIPE_SECRET_KEY
firebase functions:secrets:set STRIPE_WEBHOOK_SECRET
firebase deploy --only functions
```
- Lägg en webhook i Stripe som pekar på `https://<region>-<project>.cloudfunctions.net/stripeWebhook` och använd samma webhook secret som ovan.

2) Starta appen med konfig
```bash
flutter run -d chrome \
  --dart-define=STRIPE_PRICE_10M=price_xxx \
  --dart-define=FUNC_CHECKOUT_URL=https://<region>-<project>.cloudfunctions.net/createCheckoutSession \
  --dart-define=FUNC_DECREMENT_CREDITS_URL=https://<region>-<project>.cloudfunctions.net/decrementCredits
```

3) Flöde att testa
- Gå till `/experts` eller `/guest` och tryck “Köp 10 min”.
- I Stripe Checkout använd testkort `4242 4242 4242 4242`, valfri framtida giltighet, valfri CVC.
- När du omdirigeras tillbaka ska “Kredit: Xm” visas i appbaren.
- Tryck “Ring nu” på en expert, avsluta och lämna rating.
- Kredit ska minska med uppåt avrundade minuter (t.ex. 61 sek → 2 min).

4) Vanliga fel
- “Betalning ej konfigurerad”: saknade `--dart-define` eller fel URL.
- Ingen kreditökning: webhook saknas/fel secret.
- 401 på decrement: klienten inte inloggad (anonym sign‑in sker i appen; uppdatera sidan och prova igen).

