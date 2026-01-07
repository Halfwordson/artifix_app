import { initializeApp } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';
import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { defineSecret } from 'firebase-functions/params';
import { onRequest } from 'firebase-functions/v2/https';
import Stripe from 'stripe';

initializeApp();
const db = getFirestore();

// Secrets via params (Gen2 best practice)
export const STRIPE_SECRET_KEY = defineSecret('STRIPE_SECRET_KEY');
export const STRIPE_WEBHOOK_SECRET = defineSecret('STRIPE_WEBHOOK_SECRET');

// Stripe init flyttas in i handlers för att säkra secrets i Gen2

// Pris->minut-mappning (fyll med dina riktiga Stripe Price IDs)
const PRICE_TO_MINUTES = {
  'price_1RuwlqFNGfLIq840EZPPTPo8': 10,
};

// (Frivilligt) setGuestRole togs bort för att undvika Gen1/Node mismatch i denna MVP-deploy

async function verifyAuth(req) {
  const authHeader = req.headers.authorization || '';
  const token = authHeader.startsWith('Bearer ') ? authHeader.substring(7) : null;
  if (!token) throw new Error('Missing Authorization header');
  const decoded = await getAuth().verifyIdToken(token);
  return decoded;
}

// Skapar en Stripe Checkout Session och returnerar URL att öppna
export const createCheckoutSession = onRequest({ region: 'us-central1', secrets: [STRIPE_SECRET_KEY] }, async (req, res) => {
  // CORS
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.set('Allow', 'POST');
    res.status(405).send('Method Not Allowed');
    return;
  }
  try {
    const key = STRIPE_SECRET_KEY.value();
    if (!key) {
      res.status(500).json({ error: 'Stripe not configured (missing key)' });
      return;
    }
    const stripe = new Stripe(key);

    const { priceId, quantity = 1, successUrl, cancelUrl, uid } = req.body || {};
    if (!priceId || !successUrl || !cancelUrl) {
      res.status(400).json({ error: 'Missing params' });
      return;
    }
    if (!uid) {
      res.status(400).json({ error: 'Missing uid' });
      return;
    }

    const session = await stripe.checkout.sessions.create({
      mode: 'payment',
      line_items: [{ price: priceId, quantity }],
      success_url: successUrl,
      cancel_url: cancelUrl,
      client_reference_id: uid,
      metadata: { priceId, uid },
    });
    res.json({ url: session.url, id: session.id });
  } catch (e) {
    console.error('createCheckoutSession error:', e);
    res.status(500).json({ error: String(e) });
  }
});

// Webhook för Stripe (lägg STRIPE_WEBHOOK_SECRET i miljövariabel)
export const stripeWebhook = onRequest({ region: 'us-central1', secrets: [STRIPE_WEBHOOK_SECRET] }, async (req, res) => {
  // Stripe kräver rå body för signaturverifiering
  const signature = req.headers['stripe-signature'];
  const webhookSecret = STRIPE_WEBHOOK_SECRET.value();
  let event;
  try {
    const s = new Stripe('sk_test_dummy');
    event = s.webhooks.constructEvent(req.rawBody, signature, webhookSecret);
  } catch (err) {
    console.error('❌ Webhook signature verification failed', err);
    res.status(400).send('Invalid signature');
    return;
  }

  try {
    switch (event.type) {
      case 'checkout.session.completed': {
        const session = event.data.object;
        const uid = session.metadata?.uid;
        const priceId = session.metadata?.priceId;
        const minutes = PRICE_TO_MINUTES[priceId] || 0;
        if (uid && minutes > 0) {
          await db.doc(`users/${uid}/credits/default`).set({
            minutes: FieldValue.increment(minutes),
            updatedAt: new Date().toISOString(),
          }, { merge: true });
          console.log(`✅ Credits +${minutes} min för ${uid}`);
        } else {
          console.warn('⚠️ Saknar uid eller okänt priceId i metadata', { uid, priceId });
        }
        break;
      }
      default: {
        console.log(`ℹ️ Ohanterad event-typ: ${event.type}`);
      }
    }
    res.status(200).send('ok');
  } catch (err) {
    console.error('❌ Webhook processing error', err);
    res.status(500).send('internal error');
  }
});

// Säkert decrement av credits efter avslutat samtal
export const decrementCredits = onRequest(async (req, res) => {
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  if (req.method === 'OPTIONS') {
    res.status(204).send('');
    return;
  }
  if (req.method !== 'POST') {
    res.status(405).json({ error: 'Method not allowed' });
    return;
  }
  try {
    const decoded = await verifyAuth(req);
    const { minutes } = req.body || {};
    const uid = decoded.uid;
    const n = parseInt(minutes, 10);
    if (!Number.isFinite(n) || n <= 0) {
      res.status(400).json({ error: 'minutes måste vara > 0' });
      return;
    }
    const ref = db.doc(`users/${uid}/credits/default`);
    await db.runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      const current = (snap.exists && snap.data().minutes) ? parseInt(snap.data().minutes, 10) : 0;
      if (current < n) {
        throw new Error('Insufficient credits');
      }
      tx.set(ref, { minutes: current - n, updatedAt: new Date().toISOString() }, { merge: true });
    });
    res.json({ ok: true });
  } catch (err) {
    console.error('❌ decrementCredits error', err);
    const msg = String(err);
    if (msg.includes('Insufficient')) {
      res.status(400).json({ error: 'Insufficient credits' });
    } else if (msg.includes('Missing Authorization')) {
      res.status(401).json({ error: 'Unauthorized' });
    } else {
      res.status(500).json({ error: msg });
    }
  }
});
