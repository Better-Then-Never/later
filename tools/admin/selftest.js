// Runs the admin scripts against throwaway emulators (`npm run selftest`).
'use strict';

const assert = require('node:assert/strict');
const { init } = require('./common');
const { setAdmin } = require('./set-admin');
const { setVerified } = require('./set-verified');
const { backfillCounts } = require('./backfill-counts');
const { recountWorld } = require('./recount-world');
const { announce, functionsAdmin } = require('./announce');
const { sealWaitingCapsules } = require('./seal-waiting-capsules');

(async () => {
  const { db, auth } = init([]);
  const user = await auth.createUser({ email: 'boss@later.test', password: 'emulator-only-123' });
  await db.doc('usernames/temka_ink').set({ uid: user.uid });
  await db.doc(`users/${user.uid}`).set({ uid: user.uid, username: 'temka_ink' });

  assert.deepEqual(await setAdmin(auth, 'boss@later.test'), { uid: user.uid, admin: true });
  assert.equal((await auth.getUser(user.uid)).customClaims.admin, true);
  await setAdmin(auth, user.uid, true);
  assert.equal((await auth.getUser(user.uid)).customClaims.admin, undefined);

  const dry = await setVerified(db, ['temka_ink', 'nobody'], { dryRun: true });
  assert.deepEqual(dry.missing, ['nobody']);
  assert.equal((await db.doc(`users/${user.uid}`).get()).get('verified'), undefined);
  await setVerified(db, ['temka_ink']);
  assert.equal((await db.doc(`users/${user.uid}`).get()).get('verified'), true);
  await setVerified(db, ['temka_ink'], { revoke: true });
  assert.equal((await db.doc(`users/${user.uid}`).get()).get('verified'), false);

  // Backfill: two followers, one following, two capsules (one public).
  await db.doc(`users/${user.uid}/followers/a`).set({ x: 1 });
  await db.doc(`users/${user.uid}/followers/b`).set({ x: 1 });
  await db.doc(`users/${user.uid}/following/c`).set({ x: 1 });
  await db.collection('capsules').add({ ownerId: user.uid, privacy: 'public' });
  await db.collection('capsules').add({ ownerId: user.uid, privacy: 'friends' });
  const dryRun = await backfillCounts(db, { dryRun: true });
  assert.equal(dryRun.changed, 1);
  assert.equal((await db.doc(`users/${user.uid}`).get()).get('followerCount'), undefined);
  await backfillCounts(db);
  const counted = (await db.doc(`users/${user.uid}`).get()).data();
  assert.equal(counted.followerCount, 2);
  assert.equal(counted.followingCount, 1);
  assert.deepEqual(counted.stats, { capsules: 2, publicCapsules: 1 });
  assert.equal((await backfillCounts(db)).changed, 0, 'running again changes nothing');

  // The Passport's counts: only capsules that exist; a town without any stays at 0.
  const summary = db.doc(`users/${user.uid}/world/summary`);
  await summary.set({
    countryCount: 1,
    cityCount: 2,
    countries: { PL: { capsules: 9, cities: { Warszawa: 7, 'Kraków': 2 } } },
  });
  const { Timestamp: Ts } = require('firebase-admin/firestore');
  await db.collection('capsules').add({
    ownerId: user.uid, countryCode: 'PL', placeName: 'Warszawa',
    capturedAt: Ts.fromDate(new Date('2026-10-18T10:00:00Z')),
  });
  const worldDry = await recountWorld(db, { dryRun: true });
  assert.deepEqual(worldDry, { summaries: 1, changed: 1 });
  assert.equal((await summary.get()).get('countries').PL.capsules, 9);
  await recountWorld(db);
  const pl = (await summary.get()).get('countries').PL;
  assert.deepEqual({ capsules: pl.capsules, cities: pl.cities }, { capsules: 1, cities: { Warszawa: 1, 'Kraków': 0 } });
  assert.equal(pl.firsts.Warszawa.toDate().toISOString(), '2026-10-18T10:00:00.000Z', 'the town gets its date');
  assert.equal(pl.firsts['Kraków'], undefined, 'no capsule left there: no date to give');
  assert.equal((await summary.get()).get('cityCount'), 2, 'the stamps stay');
  assert.equal((await recountWorld(db)).changed, 0, 'running again changes nothing');

  // Sealing capsules that wait for their date (capsule v3 B3).
  const { Timestamp } = require('firebase-admin/firestore');
  const inADay = Timestamp.fromMillis(Date.now() + 24 * 3600 * 1000);
  await db.doc('capsules/wait').set({
    ownerId: user.uid, imageUrl: 'https://img', thumbUrl: 'https://thumb',
    description: 'Hi', title: 'Lake', openAt: inADay,
  });
  await db.doc('capsules/past').set({
    ownerId: user.uid, imageUrl: 'https://img', openAt: Timestamp.fromMillis(Date.now() - 1000),
  });
  const sealDry = await sealWaitingCapsules(db, { dryRun: true });
  assert.deepEqual(sealDry, { waiting: 1, sealed: 1, skipped: 0 });
  assert.equal((await db.doc('capsules/wait').get()).get('imageUrl'), 'https://img');
  await sealWaitingCapsules(db);
  const waiting = (await db.doc('capsules/wait').get()).data();
  assert.equal(waiting.sealed, true);
  assert.equal(waiting.imageUrl, undefined);
  assert.equal(waiting.description, undefined);
  assert.deepEqual((await db.doc('capsules/wait/sealed/content').get()).data(), {
    imageUrl: 'https://img', thumbUrl: 'https://thumb', description: 'Hi',
  });
  assert.equal((await db.doc('capsule_schedule/wait').get()).get('kind'), 'release');
  assert.equal((await db.doc('capsules/past').get()).get('imageUrl'), 'https://img', 'open ones stay');
  assert.deepEqual(await sealWaitingCapsules(db), { waiting: 1, sealed: 0, skipped: 1 }, 'once');

  // Announcement: written with the functions' firebase-admin (its server
  // timestamp failed to serialize with this folder's copy); FCM stands in.
  const fadmin = functionsAdmin();
  fadmin.initializeApp({ projectId: 'demo-later-admin' });
  const sent = [];
  const result = await announce(
    { db: fadmin.firestore(), messaging: { send: async (m) => sent.push(m) && 'id' } },
    { title: { en: 'Hello' }, body: { en: 'Test' }, languages: ['en', 'ru'] },
  );
  assert.equal(result.sent, 2);
  assert.deepEqual(sent.map((m) => m.topic).sort(), ['news_en', 'news_ru']);
  const stored = await db.collection('announcements').doc(result.id).get();
  assert.equal(stored.get('title').ru, 'Hello', 'missing languages fall back to English');
  assert.ok(stored.get('createdAt'), 'the server timestamp was written');

  console.log('admin scripts: all checks passed');
})().catch((e) => {
  console.error(e);
  process.exit(1);
});
