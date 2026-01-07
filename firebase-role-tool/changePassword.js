// changePassword.js
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });

(async () => {
  const email = process.argv[2];
  const newPass = process.argv[3];
  if (!email || !newPass) {
    console.error('Usage: node changePassword.js <email> <newPass>');
    process.exit(1);
  }
  const auth = getAuth();
  const user = await auth.getUserByEmail(email);
  await auth.updateUser(user.uid, { password: newPass });
  console.log(`✅ Password updated for ${email}`);
  process.exit(0);
})().catch(err => {
  console.error('❌', err.errorInfo?.message || err.message || err);
  process.exit(1);
});
