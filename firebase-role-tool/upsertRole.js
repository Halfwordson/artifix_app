const { initializeApp, cert } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const serviceAccount = require('./serviceAccountKey.json');
initializeApp({ credential: cert(serviceAccount) });

async function upsertRole(email, role, tempPassword = 'Temp!123456') {
  const auth = getAuth();
  let user;
  try {
    user = await auth.getUserByEmail(email);
  } catch (e) {
    if (e.code === 'auth/user-not-found') {
      user = await auth.createUser({ email, password: tempPassword });
      console.log(`👤 Skapade user ${email} med temporärt lösen: ${tempPassword}`);
    } else {
      throw e;
    }
  }
  await auth.setCustomUserClaims(user.uid, { role });
  console.log(`✅ Satt role="${role}" för ${email} (uid: ${user.uid})`);
}

(async () => {
  const [, , role, email, tempPass] = process.argv;
  if (!role || !email) {
    console.error('Usage: node upsertRole.js <role> <email> [tempPassword]');
    process.exit(1);
  }
  await upsertRole(email, role, tempPass);
  process.exit(0);
})().catch(e => { console.error('❌', e); process.exit(1); });
