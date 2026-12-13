// The pages behind shared links (lib/links.js): what each address is, what
// of a capsule or a person may be shown, and the card a messenger reads.
'use strict';

const { test, describe } = require('node:test');
const assert = require('node:assert/strict');
const { Timestamp } = require('firebase-admin/firestore');
const { ctx, addUser } = require('./helpers');
const links = require('../lib/links');

/** No pictures in storage. */
const bucket = { name: 'b', file: () => ({ exists: async () => [false] }) };
const services = () => ({ db: ctx.db, bucket });
const ORIGIN = 'https://later.example';
const later = () => Timestamp.fromDate(new Date(Date.now() + 30 * 86400000));
const earlier = () => Timestamp.fromDate(new Date(Date.now() - 86400000));

function reply() {
  const r = { headers: {}, code: 200, body: null, to: null };
  r.status = (c) => ((r.code = c), r);
  r.set = (k, v) => ((r.headers[k] = v), r);
  r.send = (b) => ((r.body = b), r);
  r.redirect = (c, to) => ((r.code = c), (r.to = to), r);
  return r;
}
const ask = async (path, query = {}) => {
  const res = reply();
  await links.handle(services(), { path, query, headers: { host: 'later.example' } }, res);
  return res;
};

describe('shared links', () => {
  test('addresses: /u/name, /c/id, the old ones, the home page; nothing else', () => {
    assert.deepEqual(links.route('/u/bob'), { kind: 'profile', ref: 'bob' });
    assert.deepEqual(links.route('/c/abc123'), { kind: 'capsule', id: 'abc123' });
    assert.deepEqual(links.route('/', { userId: 'u1' }), { kind: 'profile', ref: 'u1' });
    assert.deepEqual(links.route('/', { capsuleId: 'c1' }), { kind: 'capsule', id: 'c1' });
    assert.deepEqual(links.route('/'), { kind: 'home' });
    assert.equal(links.route('/x/bob'), null);
    assert.equal(links.route('/u/bob/more'), null);
    assert.equal(links.route('/u/%E0%A4%A'), null);
  });

  test('a profile by its username: the card says who; by its id, on to the username', async () => {
    await addUser('uid1', { name: 'Bob <b>Stone</b>', username: 'bob.stone', about: 'Hi "there"' });
    await ctx.db.collection('usernames').doc('bob.stone').set({ uid: 'uid1' });
    const page = await ask('/u/bob.stone');
    assert.equal(page.code, 200);
    assert.match(page.body, /<meta property="og:title" content="Bob &lt;b&gt;Stone&lt;\/b&gt; \(@bob\.stone\) on Later">/);
    assert.match(page.body, /<meta property="og:description" content="Hi &quot;there&quot;">/);
    assert.match(page.body, /<meta property="og:url" content="https:\/\/later\.example\/u\/bob\.stone">/);
    assert.match(page.body, /href="later:\/\/profile\/uid1"/);
    assert.ok(!page.body.includes('<b>Stone</b>'), 'a name is never markup');
    // By account id, in capitals, or as the old link: one address.
    assert.equal((await ask('/u/uid1')).to, '/u/bob.stone');
    assert.equal((await ask('/u/Bob.Stone')).to, '/u/bob.stone');
    assert.equal((await ask('/', { userId: 'uid1' })).to, '/u/bob.stone');
    assert.equal((await ask('/u/nobody')).code, 404);
  });

  test('a person\'s picture goes out from here, as a picture', async () => {
    await addUser('uid2', { name: 'Eve', username: 'eve' });
    await ctx.db.collection('usernames').doc('eve').set({ uid: 'uid2' });
    const jpeg = Buffer.from([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3, 4]);
    const stored = { 'userdata/uid2/assets/images/profile_image': jpeg };
    const withPhoto = {
      name: 'b',
      file: (path) => ({ exists: async () => [path in stored], download: async () => [stored[path]] }),
    };
    const get = async (path) => {
      const res = reply();
      await links.handle({ db: ctx.db, bucket: withPhoto }, { path, query: {}, headers: { host: 'later.example' } }, res);
      return res;
    };
    assert.deepEqual(links.route('/u/eve/photo.jpg'), { kind: 'photo', ref: 'eve' });
    const page = await get('/u/eve');
    assert.match(page.body, /og:image" content="https:\/\/later\.example\/u\/eve\/photo\.jpg"/);
    const photo = await get('/u/eve/photo.jpg');
    assert.equal(photo.code, 200);
    assert.equal(photo.headers['Content-Type'], 'image/jpeg');
    assert.deepEqual(photo.body, jpeg);
    // Bytes that are no picture are not handed out; nor is a picture nobody has.
    stored['userdata/uid2/assets/images/profile_image'] = Buffer.from('<script>alert(1)</script>');
    assert.equal((await get('/u/eve/photo.jpg')).code, 404);
    assert.equal((await ask('/u/eve/photo.jpg')).code, 404);
    assert.equal((await ask('/u/nobody/photo.jpg')).code, 404);
  });

  test('a public open capsule shows its words; its photo is for unwrapping in the app', async () => {
    await addUser('owner', { name: 'Ann' });
    await ctx.db.collection('capsules').doc('open1').set({
      ownerId: 'owner', privacy: 'public', title: 'Sunset', color: 'blue', placeName: 'Gdańsk',
      imageUrl: 'https://img.example/p.jpg', createdAt: earlier(),
    });
    const c = await links.loadCapsule(services(), 'open1');
    assert.equal(c.state, 'open');
    const page = await ask('/c/open1');
    assert.match(page.body, /og:title" content="Sunset · a time capsule on Later"/);
    assert.ok(!page.body.includes('p.jpg'), 'the photo is never on the page');
    assert.match(page.body, /og:image" content="https:\/\/later\.example\/img\/share\.png"/);
    assert.match(page.body, /Left by Ann · Gdańsk/);
    assert.match(page.body, /href="later:\/\/capsule\/open1"/);
    assert.equal((await ask('/', { capsuleId: 'open1' })).to, '/c/open1');
  });

  test('a public capsule that waits shows its title and day, never its photo', async () => {
    await addUser('owner', { name: 'Ann' });
    const base = { ownerId: 'owner', privacy: 'public', title: 'For next year', imageUrl: 'https://img.example/secret.jpg' };
    await ctx.db.collection('capsules').doc('wait1').set({ ...base, openAt: later() });
    await ctx.db.collection('capsules').doc('wait2').set({ ...base, openWhere: 'here' });
    await ctx.db.collection('capsules').doc('wait3').set({ ...base, sealed: true, showAuthor: false });
    for (const id of ['wait1', 'wait2', 'wait3']) {
      const page = await ask(`/c/${id}`);
      assert.equal((await links.loadCapsule(services(), id)).state, 'waiting', id);
      assert.ok(!page.body.includes('secret.jpg'), id);
      assert.match(page.body, /og:image" content="https:\/\/later\.example\/img\/share\.png"/);
    }
    assert.match((await ask('/c/wait1')).body, /Opens on \d/);
    assert.match((await ask('/c/wait2')).body, /Waits to be opened at its place/);
    assert.ok(!(await ask('/c/wait3')).body.includes('Ann'), 'the author stays hidden when asked');
  });

  test('a capsule for friends or private shows nothing of itself', async () => {
    await addUser('owner', { name: 'Ann' });
    for (const privacy of ['friends', 'private']) {
      await ctx.db.collection('capsules').doc(privacy).set({
        ownerId: 'owner', privacy, title: 'Our secret', placeName: 'Home', imageUrl: 'https://img.example/secret.jpg',
      });
      const page = await ask(`/c/${privacy}`);
      assert.equal(page.code, 200);
      for (const hidden of ['Our secret', 'secret.jpg', 'Ann', 'Home']) assert.ok(!page.body.includes(hidden), `${privacy}: ${hidden}`);
      assert.match(page.body, /og:title" content="A time capsule on Later"/);
      assert.match(page.body, /href="later:\/\/capsule\//);
    }
    assert.equal((await ask('/c/none')).code, 404);
    assert.equal((await ask('/c/..%2Fusers')).code, 404);
  });

  test('the home page, and every language has every word', async () => {
    const page = await ask('/');
    assert.equal(page.code, 200);
    assert.match(page.body, /og:title" content="Later · time capsules on a map"/);
    const keys = Object.keys(links.WORDS.en).sort();
    for (const [lang, words] of Object.entries(links.WORDS)) assert.deepEqual(Object.keys(words).sort(), keys, lang);
  });
});
