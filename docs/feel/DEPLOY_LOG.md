# DEPLOY_LOG.md: production deploy, night of 17–18 Oct 2026

Run at the owner's request ("deploy, then release"), project `later-da778`, from the night-session branch with
#79 merged into it (`ce75af7`). Order: backend first, then the release (merging #78). Times are CEST.

## What was done
| # | Step | Result |
|---|---|---|
| 1 | Storage delete rights for `later-functions` (BACKEND_CHANGES.md §2) | Already in place: `roles/storage.objectAdmin` on `gs://later-da778.firebasestorage.app` (granted on 17 Oct). Nothing changed. |
| 2 | `firebase deploy --only firestore:rules,firestore:indexes,storage` | ✓ 00:59. Rules of #77 + #78 + #79 (additive; the released app keeps working). |
| 3a | Cloud Scheduler API | Enabled by the Firebase CLI during the functions dry run (needed by `sendStreakReminders`). |
| 3b | 14 new Firestore-triggered functions, first created with gcloud | ✓ 01:03–01:10, `europe-west1` with an `eur3` trigger, `later-functions` as the run and build account (the default build account no longer exists): acceptGroupInvite, sendMessageReactionNotification, deleteChatFile, countFollowerAdded, countFollowerRemoved, countFollowingAdded, countFollowingRemoved, onReactionWritten, onCommentCreated, onCommentDeleted, onFriendRequestCreated, onFriendRequestUpdated, updateCapsuleStats, onCapsuleViewed. |
| 3c | `sendStreakReminders` (scheduled) and `sendAnnouncement` (callable), first created with gcloud | ✓ 01:17, `us-central1`, as HTTP functions carrying the labels the CLI expects (`deployment-scheduled`, `deployment-callable`). The first attempt of `sendStreakReminders` failed on a mistake in my script (a wrong entry point) and was fixed by the redeploy; without the labels the CLI refused to take them over. |
| 3d | `firebase deploy --only functions:<21 names>` | ✓ 01:19: the 5 existing and the 16 new functions updated by the CLI; Cloud Scheduler job `firebase-schedule-sendStreakReminders-us-central1` (every 60 minutes, enabled). No errors in the functions' logs afterwards. |
| 4 | `firebase deploy --only hosting` | ✓ `/`, `privacy.html`, `terms.html` answer 200; `/?capsuleId=<id>` serves the new share page. |
| 5a | `tools/admin/backfill-counts.js` (dry run, then for real) | ✓ 35 accounts written; a second dry run finds nothing to change. |
| 5b | `tools/admin/backfill-name-search.js` (dry run, then for real) | ✓ 35 accounts written (none had "Find me by name" off); a second dry run: 35 up to date. |
| 5c | `entitlements/limits` | ✓ created with today's numbers `{capsulesPerWeek: null, loopFrames: 10, coAuthors: 5, groupMembers: 20, pinnedFriends: 3}`. |
| 6 | Merge #78 into `main` | Publishes the release (`release.yml`), after its CI is green. |

The data scripts used the owner's gcloud login as application default credentials through an environment variable
for the run only; nothing was written to disk or to the repository.

## Not done, on purpose
- `syncContactIndex` and `matchContacts`: not deployed while `FeatureFlags.contactSuggestions` is off
  (BACKEND_CHANGES.md §7 has the steps for when it goes on).
- `unlockAchievements`: never reached production, so there was nothing to delete.
- `tools/admin/set-admin.js` (the admin claim for announcements): needs your account's email:
  `node set-admin.js <your-email> --project later-da778 --production` (from `tools/admin`, after
  `gcloud auth application-default login`).
- `tools/admin/set-verified.js`: your decision ("amo b3", docs/ux/BLOCKERS.md).
- Streaks, places and distance start counting from tonight (not rebuilt from history, as DEPLOY.md says).

## Morning checks
1. The release: install the APK from the newest GitHub release, sign in with a real account.
2. Pushes, the list in `docs/feel/BLOCKERS.md`: a message, a reaction, a comment, a friend request and an achievement,
   with the app in the foreground, in the background and closed; vibration off; quiet hours.
3. Features against production: a photo message, a group, a voice message, a co-authored capsule, a share link, a new
   capsule's stamp in the passport, the streak on the map.
4. The Firebase console: function errors, Firestore reads (the new functions add a few reads per event:
   BACKEND_CHANGES.md "Cost" lines).
5. The CLI warns that `firebase-functions` is outdated in `functions/package.json`: upgrade in a later change, not
   during a deploy.

## Rollback
- Rules: `git show 8e16d84:firestore.rules > firestore.rules && firebase deploy --only firestore:rules` (and the same
  for `storage.rules`); the app falls back to the older document shapes.
- Functions: the new ones only react to new documents; delete any in the console. The five older ones run the
  new code; redeploying from `8e16d84` brings back #77's version.

# Capsule v3 phase 3 (locked capsules), 1 Nov 2026

Run at the owner's request ("deploy it and install on my phone"), project `later-da778`, from `feature/capsule-v3`
(`c4b021e`). Times are CET.

| # | Step | Result |
|---|---|---|
| 1 | `firebase deploy --only firestore:rules` | ✓ ~20:05. Sealed capsules, `users/{uid}/unlocked`, `crop`, `openWhere`; additive (the released app writes unsealed capsules, still valid). |
| 2 | gcloud first-create of the four new functions | ✓ 20:09–20:12. `queueCapsuleOpening` (created) and `cleanupCapsule` (deleted) on `capsules/{capsuleId}` in `europe-west1`, `eur3` trigger; `releaseOpenedCapsules` (label `deployment-scheduled`) and `unlockCapsule` (label `deployment-callable`) in `us-central1`; `later-functions` as run and build account. |
| 3 | `firebase deploy --only functions:<the four>` | ✓ after a retry with `FUNCTIONS_DISCOVERY_TIMEOUT=120` (the first attempt timed out loading the code while an APK build ran). Cloud Scheduler job `firebase-schedule-releaseOpenedCapsules-us-central1`, every 5 minutes, enabled. Older functions untouched. |
| 4 | `tools/admin/seal-waiting-capsules.js` (dry run, then for real) | ✓ 1 capsule waiting for its date sealed and queued; a second dry run finds nothing to seal. |
| 5 | Release APK of `c4b021e` on the owner's phone (`adb install -r`) | ✓ signed in as before. |

Rollback: rules from `b2682af` (`git show b2682af:firestore.rules`); delete the four functions in the console. A
sealed capsule stays sealed until its date, when the release run (if still deployed) opens it; without it, older app
versions show it without a photo.

## Checked on the owner's phone (1 Nov 2026, 19:20–19:55 UTC)

All against production with private test capsules titled "Test Claude …":

- Create, "Only when I'm back here": the sheet, "Opens anytime, only within 150 m of this spot.", "Left today ·
  opens here", Approximate location switched off with "Off: opening only here needs the exact spot". Stored sealed,
  exact, no photo in the capsule, the photo and thumbnail in the sealed part.
- The map card at the spot: "You're here · 0 m away · Open"; Open → `unlockCapsule` (logged "Capsule unlocked") →
  the photo. A dated place capsule after its date: "Ready"/"You're here", Open, then the wrapping and Hold to open.
- Dated capsules (written with the admin SDK to open within minutes): queued by `queueCapsuleOpening`, released by
  the 5-minute run, "‹Title› is open" pushed to the phone; a place capsule with a date: "‹Title› is ready. It's
  waiting in Warszawa." In the app's list: the three notifications with the right sentences; a tap shows it.
- Between a capsule's date and the release run, My capsules shows its photo (read from the sealed part).
- Found and fixed (`831fba7`): the keyboard came back on the title after any menu on Create; a list on screen when a
  capsule came to its date kept the lock until rebuilt.
- `unlockCapsule` logs an App Check warning on each call (App Check is not enforced; harmless).
- Left behind: the four private test capsules (deleting them in the owner's account waits for the owner).

## 2 Nov 2026: the "is open" and "is ready" texts of the lock screen design

At the owner's request ("do it"): `firebase deploy --only functions:releaseOpenedCapsules` (✓). "‹Title› is open":
"Your capsule from 6 Oct 2025. Tap to open it." for its owner and co-authors, "Bob's capsule from …" for the friend
it was sent to; "‹Title› is ready": "A year has passed. It's waiting for you in Stavanger." (no distance: the server
does not know where the phone is). Five languages, plural rules per language (functions/lib/i18n.js).

## 2 Nov 2026: place alerts checked on the owner's phone

The owner allowed location "All the time" and turned both Places switches on. A private test place capsule 50 m
from the phone (admin SDK) → the check (run at once by turning the switch on) showed "You're near Test Claude
near — It's 50 m away. Hold to open it there."; the tap opened the map on it ("You're here · 50 m away · Open").
The test capsule was deleted afterwards (its sealed part went with it). Found and fixed on the way: the check's
entry point was not in the compiled app (nothing imported it; now kept by bootstrap.dart like the uploads'); an
alert held back by quiet hours was used up; the first check waited half an hour (now it runs when a switch is
turned on). Samsung's app freezer pauses the app's process in the background between checks; the check still ran.

## 2 Nov 2026: Profile v4 rules

At the owner's request ("deploy the rules and release it"): `firebase deploy --only firestore:rules` (✓) from
`feature/profile-v4` (977c5ff). `users/{uid}` may now carry `stampShape` (one of six), `stampColor` (a name or
`#RRGGBB`) and `homeTown` (at most 40 characters), written by their owner only. Rules tests 91/91 before the deploy.
No functions, indexes or data changed. Older apps never write these fields and read profiles as before.

## 2 Nov 2026: the server streak push retired

At the owner's request ("retire the old streak push and deploy it"): `firebase functions:delete sendStreakReminders
--region us-central1` (✓); its Cloud Scheduler job went with it (only `releaseOpenedCapsules` is scheduled now).
The reminder is scheduled on the phone since Profile v4 (#87). The code, its test and its push texts are removed
on `fix/retire-streak-push`; functions tests 75/75. `notifications.streakReminder` in settings is left in place
(older apps still write it; nothing reads it).

## 3 Dec 2026: profile design rules

At the owner's request ("do 1"): `firebase deploy --only firestore:rules --project later-da778` (✓) from
`feature/profile-design-build`: names at most 40 characters (was 100); `users/{uid}/followers` and `following`
readable by any signed-in user (the Followers / Following lists, visible to everyone, owner 2 Nov). Additive for
reading; the released app (v0.0.38) asks for names up to 100, so a name over 40 is now refused on save. Rollback:
`git show 7fd05ff:firestore.rules`.

## 3 Dec 2026: deleted capsules leave the counts

At the owner's request ("yes go"; the Passport said 16 capsules, Poland 9, the profile 8). From
`fix/profile-feedback` (b911f32, functions otherwise equal to main):
- `uncountDeletedCapsule` (capsules/{id} deleted) first-created with gcloud in `europe-west1`, `eur3` trigger,
  `later-functions` as run and build account (✓ 20:19 UTC), then `firebase deploy --only
  functions:uncountDeletedCapsule` (✓). It takes one off `stats.capsules` / `publicCapsules` and off the country and
  town in `users/{uid}/world/summary`; towns and countries stay (the stamps stay).
- `tools/admin/recount-world.js` (new) and `backfill-counts.js` with `--project later-da778 --production`, dry run
  first: world summaries 4 read, 1 changed; users 36 read, 2 changed; a second dry run changes nothing (✓).
  ADC from `%APPDATA%\gcloud\legacy_credentials\<account>\adc.json`.
- On the phone: the Passport's photo page says 8 capsules (was 16); Poland 4 (the other 4 capsules have no country:
  made before the app saved one, or the geocoder gave none).
Rollback: `gcloud functions delete uncountDeletedCapsule --region europe-west1`.

## 4 Dec 2026: a first-visit date per town

At the owner's request ("yes deploy the per-town dates"), from `feature/passport-rework` (functions differ from
main only by the Passport changes; functions tests 76/76):
- `firebase deploy --only functions:updateCapsuleStats --project later-da778` (✓): each country in
  `users/{uid}/world/summary` now keeps `firsts` (town → its first visit). Additive: older apps ignore it.
- `tools/admin/recount-world.js --project later-da778 --production`, dry run first: 4 summaries, 4 changed
  (dates filled from each town's oldest capsule that still exists); a second dry run changes nothing (✓).
Rollback: `git show main:functions/lib/gamification.js` and redeploy; `firsts` can stay (unused).

## 4 Dec 2026: usernames are given back

At the owner's request ("deploy the rules and functions too"), from `feature/auth-redesign` (188dbdc; rules tests
92/92, functions tests 76/76):
- `firebase deploy --only firestore:rules,functions:cleanupDeletedAccount --project later-da778` (✓).
- Rules: a username change must give the old reservation back in the same write (the app always did; a custom
  client could keep a pile of names). Released apps are not affected.
- `cleanupDeletedAccount`: frees every `usernames` document reserved for the deleted account, not only the
  current one.
Rollback: `git show 6178ef5~3:firestore.rules` / `functions/lib/account.js` from main before #90 and redeploy.

## 4 Dec 2026: account deletion retried, and it leaves less behind

At the owner's request ("deploy"), from `fix/security-follow-ups` (functions tests 76/76):
- `firebase deploy --only firestore:indexes` (✓): collection-group indexes on `notifications.fromUserId` and
  `settings.pinnedFriends` (array-contains).
- `firebase deploy --only functions:cleanupDeletedAccount --force` (✓; `--force` only accepts the new retry
  policy): the clean-up is retried by the platform when it fails, and also removes the notifications the
  account caused in other inboxes, its entries in `sharedWith` / `coAuthors` of other people's capsules and
  other people's pins on it. Until the two indexes finish building a deletion fails and is retried.
- First attempt stopped before changing anything ("Cannot determine backend specification. Timeout after
  10000" on a busy computer); `FUNCTIONS_DISCOVERY_TIMEOUT=120` got it through.
Rollback: redeploy `functions/lib/account.js` and `functions/index.js` from main at v0.0.40; the indexes can stay.

## 12 Dec 2026: co-author requests

At the owner's request ("yes" to deploying the rules and the functions), from `fix/map-card-wrapped`
(rules tests 81/81, functions tests 77/77):
- `firebase deploy --only firestore:rules` (✓): a capsule may carry `coAuthorInvites` (friends asked to be
  co-authors); the person asked may read it and answers for themselves only (yes moves them to
  `coAuthors`, no takes them off). Apps from before still write `coAuthors` directly, as allowed before.
- `firebase deploy --only functions:sendCapsuleNotification,functions:cleanupDeletedAccount --force` (✓):
  the people asked get a `coAuthorInvite` notification and push; a deleted account is taken off
  `coAuthorInvites` too.
Rollback: `firestore.rules`, `functions/lib/notify.js`, `functions/lib/account.js` and `functions/lib/i18n.js`
from main at v0.0.45 and redeploy; a newer app then loses the co-authors chosen on a new capsule.

## 13 Dec 2026: backups and clean-up of the database

At the owner's request ("remove trash but first check", then "can you set up all of this"), on `later-da778`:
- Clean-up, each document saved first to `D:\Projects\Later\firestore-backups\cleanup-2026-12-13.json` (outside the
  repository): the 27 documents of the old top-level `notifications` (nothing reads or writes it), one `users`
  document with only `followingCount` and no account, 5 friend requests with a person who has no account, 4
  notifications about deleted capsules, one chat without messages. 38 documents.
- `gcloud firestore databases update --enable-pitr --delete-protection` (✓): any moment of the last 7 days can be
  read back, and the database cannot be deleted by mistake.
- `gcloud firestore backups schedules create`: daily kept 7 days, weekly (Sunday) kept 4 weeks (✓).
Undo: `gcloud firestore databases update --no-enable-pitr --no-delete-protection`;
`gcloud firestore backups schedules delete`.

## 13 Dec 2026: the pages behind shared links

At the owner's request ("yes, deploy and merge"), from `feature/share-links` (functions tests 83/83):
- `gcloud functions deploy linkPage --gen2 --trigger-http --allow-unauthenticated` in `us-central1` with the
  `later-functions` service and build accounts (a first creation), then
  `firebase deploy --only functions:linkPage --force` (✓): the function that writes the pages for `/`,
  `/u/<username>` and `/c/<capsuleId>` with the card a messenger shows.
- `firebase deploy --only hosting` (✓): the site in the app's look, the rewrites to `linkPage`, `/ios.html`
  (the steps to install on an iPhone) and `/.well-known/assetlinks.json` (Android opens the links in the app).
  The one static landing page is gone; `?userId=` and `?capsuleId=` links lead on to the new addresses.
- Checked live: `/`, `/c/<a real capsule>` (card with title, author and photo), the old capsule link (302),
  `/u/<a name nobody has>` (404), the static pages and `assetlinks.json` (200).
Rollback: `firebase hosting:rollback` (or redeploy `public/` and `firebase.json` from main at v0.0.47);
`linkPage` can stay, nothing else calls it.

## 13 Dec 2026: a capsule's photo is not on its shared page

At the owner's request ("yes"), from `fix/link-no-photo` (functions tests 83/83):
- `firebase deploy --only functions:linkPage --force` (✓): a public open capsule shows its wrapping, title,
  author and place; its photo is neither on the page nor in the card a messenger shows (in the app it is seen
  only by unwrapping). Hosting keeps a page for up to 5 minutes, so the photo was gone a little later.
Rollback: `functions/lib/links.js` from main at v0.0.48 and redeploy.

## 13 Dec 2026: a profile link's card shows the person's picture

At the owner's request ("yes, deploy and merge"), from `fix/link-profile-photo` (functions tests 84/84):
- `firebase deploy --only functions:linkPage --force` (✓): `/u/<username>/photo.jpg` sends the person's
  picture as a picture (storage hands the app's uploads out as `application/octet-stream`, which a messenger
  will not show), and the profile page's card points there. Checked live: `image/jpeg`, 9 KB.
Rollback: `functions/lib/links.js` from main at 4bf06742 and redeploy.

## 13 Dec 2026: a username changed by hand

At the owner's request: the username `va_d9` became `va_d999` (one user; the new name was free). In one
transaction, as the app does it: `users/{uid}.username`, the new `usernames/va_d999` made, the old
`usernames/va_d9` removed. Checked after: the profile reads `va_d999`, `/u/va_d999` opens.
Rollback: the same change the other way round.
