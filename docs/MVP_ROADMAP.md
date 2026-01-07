# Artifix – MVP Roadmap

## Klar (nuvarande status)
- Booking-flöde (admin/handyman/guest) med enum-status, claim och CSV-export
- Firestore-regler (skydd för createdAt, claim, admin writes)
- Handyman: Mina uppdrag + Tillgängliga uppdrag (claim)
- Pagination (adminlistan) + UX-förbättringar (to-top, empty states)
- Expert-profil (experts) + Admin-CRUD + Gästlista (ring nu)
- CallSession loggning (start, slut med duration, rating)
- Admin-vy för samtal med CSV-export
- UI-länkar: Gäst till `/experts`, Admin till `/admin/experts`, `/admin/call-sessions`
- Stripe MVP: Checkout (10-min paket) + webhook → credits + debitering efter samtal
 - Expertansökan: publik ruta `/expert-apply` + Firestore-lagring

## Nästa (Post‑MVP QA & Release)
1. QA-rökprov på iPhone
   - Gäst → köp 10m → ring → slutlogg → betyg → adminlistor
2. Småpolish
   - Tooltip/label på admin‑switchar (t.ex. `isOnline`), copy‑texter
3. Release
   - Versionsbump, changelog, ikon/splash‑kontroll

## Senare
- Video-samtal, hembesök, BRF-abonnemang
- Full claims-baserad router (server-satta roller via Functions/Blaze)


