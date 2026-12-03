#!/usr/bin/env node
// One-off after deploying uncountDeletedCapsule (3 Dec 2026): the Passport's
// counts per country and town (users/{uid}/world/summary) counted every
// capsule ever left, deleted ones too. This counts the capsules that exist
// now and writes those numbers. Countries and towns stay, at 0 when their
// capsules are gone, so the stamps stay like a passport's. It also fills each
// town's first visit (`firsts`) from its oldest capsule that still exists,
// keeping an earlier date already saved. Safe to run again.
// Run backfill-counts.js too: it recounts the profile's capsule total.
//
//   node recount-world.js [--dry-run] [--project <id> --production]
'use strict';

const { init } = require('./common');

// The same keys as functions/lib/gamification.js (countryOf, cityOf).
function countryOf(capsule) {
  const code = capsule && capsule.countryCode;
  return typeof code === 'string' && /^[A-Z]{2}$/.test(code) ? code : null;
}

function cityOf(capsule) {
  const name = capsule && capsule.placeName;
  if (typeof name !== 'string') return null;
  const clean = name.replace(/[./]/g, ' ').replace(/\s+/g, ' ').trim().slice(0, 80);
  return clean && !/^__.*__$/.test(clean) ? clean : null;
}

/** A Firestore Timestamp or Date as a Date, or null. */
function toDate(value) {
  if (!value) return null;
  if (value instanceof Date) return value;
  return typeof value.toDate === 'function' ? value.toDate() : null;
}

async function recountWorld(db, { dryRun = false } = {}) {
  const report = { summaries: 0, changed: 0 };
  const summaries = await db.collectionGroup('world').get();
  for (const doc of summaries.docs) {
    if (doc.id !== 'summary') continue;
    const uid = doc.ref.parent.parent.id;
    report.summaries++;
    const saved = doc.data();
    const countries = {};
    for (const [code, entry] of Object.entries(saved.countries || {})) {
      const cities = {};
      for (const city of Object.keys(entry.cities || {})) cities[city] = 0;
      countries[code] = { ...entry, capsules: 0, cities, firsts: { ...(entry.firsts || {}) } };
    }
    const capsules = await db.collection('capsules').where('ownerId', '==', uid).get();
    for (const capsule of capsules.docs) {
      const data = capsule.data();
      const entry = countries[countryOf(data)];
      if (!entry) continue;
      entry.capsules++;
      const city = cityOf(data);
      if (city && city in entry.cities) {
        entry.cities[city]++;
        const when = toDate(data.capturedAt) || toDate(data.createdAt);
        const known = toDate(entry.firsts[city]);
        if (when && (!known || when < known)) entry.firsts[city] = when;
      }
    }
    const same = Object.entries(countries).every(([code, entry]) => {
      const old = saved.countries[code];
      return (
        old.capsules === entry.capsules &&
        Object.entries(entry.cities).every(([city, n]) => (old.cities || {})[city] === n) &&
        Object.entries(entry.firsts).every(
          ([city, day]) => toDate((old.firsts || {})[city])?.getTime() === toDate(day).getTime(),
        )
      );
    });
    if (same) continue;
    report.changed++;
    if (!dryRun) await doc.ref.update({ countries });
  }
  return report;
}

if (require.main === module) {
  const { db, flags, production, projectId } = init();
  const dryRun = flags.includes('--dry-run');
  recountWorld(db, { dryRun })
    .then((r) => console.log(`${production ? projectId : 'emulator'}${dryRun ? ' (dry run)' : ''}:`, JSON.stringify(r)))
    .catch((e) => {
      console.error(e.message);
      process.exit(1);
    });
}

module.exports = { recountWorld };
