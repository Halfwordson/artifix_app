// setRole.js (CommonJS)
const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');

const serviceAccount = require('./serviceAccountKey.json');

initializeApp({ credential: cert(serviceAccount) });

async function setRoleByEmail(email, role) {
  const auth = getAuth();
  const user = await auth.getUserByEmail(email);
  await auth.setCustomUserClaims(user.uid, { role });
  console.log(`✅ Satt role="${role}" för ${email} (uid: ${user.uid})`);
}

async function main() {
  const [, , role, email] = process.argv;
  if (!role || !email) {
    console.error('Usage: node setRole.js <role> <email>');
    console.error('Ex:    node setRole.js admin admin@artifix.se');
    process.exit(1);
  }
  const allowed = ['admin', 'handyman', 'guest'];
  if (!allowed.includes(role)) {
    console.error(`Role måste vara en av: ${allowed.join(', ')}`);
    process.exit(1);
  }
  try {
    await setRoleByEmail(email, role);
    process.exit(0);
  } catch (e) {
    console.error('❌ Fel:', e.errorInfo?.message || e.message || e);
    process.exit(1);
  }
}

main();
