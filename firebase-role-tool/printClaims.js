// printClaims.js
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const sa = require('./serviceAccountKey.json');

initializeApp({ credential: cert(sa) });

(async () => {
  const email = process.argv[2];
  if (!email) { console.error('Usage: node printClaims.js <email>'); process.exit(1); }
  const u = await getAuth().getUserByEmail(email);
  console.log('UID:', u.uid);
  console.log('Custom claims:', u.customClaims || {});
  process.exit(0);
})().catch(e => { console.error(e); process.exit(1); });
