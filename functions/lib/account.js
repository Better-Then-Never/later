// Removes everything a deleted account leaves behind (the Auth user is
// already gone when this runs). Idempotent: running it twice is harmless.
'use strict';

const { FieldValue } = require('firebase-admin/firestore');

const BATCH_LIMIT = 450;

async function deleteDocs(db, refs) {
  for (let i = 0; i < refs.length; i += BATCH_LIMIT) {
    const batch = db.batch();
    refs.slice(i, i + BATCH_LIMIT).forEach((ref) => batch.delete(ref));
    await batch.commit();
  }
}

/**
 * Deletes the data of [uid]: profile and its subcollections, username
 * reservations, capsules and every Storage file under userdata/{uid}/, chats
 * (with their messages), friend requests, and the user's entries in other
 * users' records: friend lists, followers and following, notifications it
 * caused, capsules shared or made with it, pins. Returns counts for logs.
 */
async function deleteUserData({ db, bucket }, uid) {
  if (typeof uid !== 'string' || !/^[A-Za-z0-9]{1,128}$/.test(uid)) {
    throw new Error('invalid uid');
  }
  const userRef = db.collection('users').doc(uid);
  const user = await userRef.get();
  const data = user.exists ? user.data() : {};
  const report = {
    friends: 0, requests: 0, follows: 0, capsules: 0, chats: 0, reactions: 0, comments: 0,
    notifications: 0, shared: 0, pins: 0,
  };

  // Other users' friend lists.
  const friends = Array.isArray(data.friends) ? data.friends.filter((f) => typeof f === 'string') : [];
  for (let i = 0; i < friends.length; i += BATCH_LIMIT) {
    const batch = db.batch();
    for (const friend of friends.slice(i, i + BATCH_LIMIT)) {
      batch.set(db.collection('users').doc(friend), { friends: FieldValue.arrayRemove(uid) }, { merge: true });
    }
    await batch.commit();
  }
  report.friends = friends.length;

  // Friend requests in both directions.
  const requests = await Promise.all([
    db.collection('friend_requests').where('fromUserId', '==', uid).get(),
    db.collection('friend_requests').where('toUserId', '==', uid).get(),
  ]);
  const requestRefs = requests.flatMap((q) => q.docs.map((d) => d.ref));
  await deleteDocs(db, requestRefs);
  report.requests = requestRefs.length;

  // The other side of follows: users/{x}/following/{uid} and
  // users/{y}/followers/{uid}.
  const [followers, following] = await Promise.all([
    userRef.collection('followers').get(),
    userRef.collection('following').get(),
  ]);
  const followRefs = [
    ...followers.docs.map((d) => db.collection('users').doc(d.id).collection('following').doc(uid)),
    ...following.docs.map((d) => db.collection('users').doc(d.id).collection('followers').doc(uid)),
  ];
  await deleteDocs(db, followRefs);
  report.follows = followRefs.length;

  // Capsules with their reactions and comments (images with the Storage
  // prefix below).
  const capsules = await db.collection('capsules').where('ownerId', '==', uid).get();
  for (const capsule of capsules.docs) {
    await db.recursiveDelete(capsule.ref);
  }
  report.capsules = capsules.size;

  // Reactions and comments on other people's capsules (their counters follow
  // through the reaction/comment triggers).
  const [reactions, comments] = await Promise.all([
    db.collectionGroup('reactions').where('uid', '==', uid).get(),
    db.collectionGroup('comments').where('authorId', '==', uid).get(),
  ]);
  await deleteDocs(db, reactions.docs.map((d) => d.ref));
  await deleteDocs(db, comments.docs.map((d) => d.ref));
  report.reactions = reactions.size;
  report.comments = comments.size;

  // What the account left in other people's records (4 Dec 2026): the
  // notifications it caused in their inboxes, its place among the people a
  // capsule of theirs was shared with or made with, and their pin on it.
  // (A block on the account stays: users/{x}/blocked/{uid} holds nothing
  // but the id of an account that no longer exists. The deletion log of
  // its capsules stays too: other phones need it to drop the pins.)
  const caused = await db.collectionGroup('notifications').where('fromUserId', '==', uid).get();
  await deleteDocs(db, caused.docs.map((d) => d.ref));
  report.notifications = caused.size;

  const [sharedWith, madeWith, askedFor] = await Promise.all([
    db.collection('capsules').where('sharedWith', 'array-contains', uid).get(),
    db.collection('capsules').where('coAuthors', 'array-contains', uid).get(),
    db.collection('capsules').where('coAuthorInvites', 'array-contains', uid).get(),
  ]);
  for (const c of sharedWith.docs) await c.ref.update({ sharedWith: FieldValue.arrayRemove(uid) });
  for (const c of madeWith.docs) await c.ref.update({ coAuthors: FieldValue.arrayRemove(uid) });
  for (const c of askedFor.docs) await c.ref.update({ coAuthorInvites: FieldValue.arrayRemove(uid) });
  report.shared = sharedWith.size + madeWith.size;

  const pinned = await db.collectionGroup('settings').where('pinnedFriends', 'array-contains', uid).get();
  for (const s of pinned.docs) await s.ref.update({ pinnedFriends: FieldValue.arrayRemove(uid) });
  report.pins = pinned.size;

  // Chats with their messages (the other participant loses them too: the
  // conversation partner no longer exists).
  const chats = await db.collection('chats').where('participants', 'array-contains', uid).get();
  for (const chat of chats.docs) {
    await db.recursiveDelete(chat.ref);
    // Photos sent in the chat, by either participant.
    await bucket.deleteFiles({ prefix: `chats/${chat.id}/` });
  }
  report.chats = chats.size;

  // Groups go on without the account.
  const groups = await db.collection('chats').where('members', 'array-contains', uid).get();
  for (const g of groups.docs) {
    await g.ref.update({ members: FieldValue.arrayRemove(uid) });
  }
  report.groups = groups.size;

  // Their entry in the contacts index and their last contacts request.
  const indexed = await db.collection('contactIndex').where('uid', '==', uid).get();
  await deleteDocs(db, indexed.docs.map((d) => d.ref));
  await db.collection('contactMatches').doc(uid).delete();

  // Every username reserved for this user (one, unless an older rule let
  // more pile up): the names are free again.
  const reserved = await db.collection('usernames').where('uid', '==', uid).get();
  await deleteDocs(db, reserved.docs.map((d) => d.ref));

  // Profile with every subcollection (tokens, notifications, follows,
  // blocks, settings, achievements, private stats) and all files.
  await db.recursiveDelete(userRef);
  await bucket.deleteFiles({ prefix: `userdata/${uid}/` });
  return report;
}

module.exports = { deleteUserData };
