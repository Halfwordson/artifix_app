// firebase-role-tool/backfillInterests.js  (CommonJS)
const { initializeApp, cert } = require('firebase-admin/app');
const { getFirestore } = require('firebase-admin/firestore');
const fs = require('fs');

// Ladda servicekontot (måste finnas i samma mapp)
const serviceAccount = JSON.parse(fs.readFileSync('./serviceAccountKey.json', 'utf8'));

initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

async function backfillInterests() {
  console.log('🚀 Startar backfill av "interests"…');
  const snap = await db.collection('interests').get();

  if (snap.empty) {
    console.log('⚠️ Inga dokument hittades i "interests". Klart.');
    return;
  }

  let batch = db.batch();
  let writesInBatch = 0;
  let updated = 0;
  let batches = 0;

  for (const doc of snap.docs) {
    const data = doc.data();
    const updates = {};
    let needsUpdate = false;

    if (data.email === '') { updates.email = null; needsUpdate = true; }
    if (data.phone === '') { updates.phone = null; needsUpdate = true; }

    if (needsUpdate) {
      batch.update(doc.ref, updates);
      writesInBatch++;
      updated++;
      if (writesInBatch === 500) {
        batches++;
        console.log(`✏️ Commit batch #${batches} (500 writes)…`);
        await batch.commit();
        batch = db.batch();
        writesInBatch = 0;
      }
    }
  }

  if (writesInBatch > 0) {
    batches++;
    console.log(`✏️ Commit sista batchen #${batches} (${writesInBatch} writes)…`);
    await batch.commit();
  }

  console.log(`✅ Klart. Uppdaterade ${updated} dokument totalt.`);
}

backfillInterests().catch((err) => {
  console.error('❌ Fel vid backfill:', err?.message || err);
  process.exit(1);
});
