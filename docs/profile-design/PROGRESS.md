# Building the profile design: progress

Branch `feature/profile-design-build` (from `design/figma-profile-flow` at `b227aef`: `main` v0.0.38 plus the
Figma docs). Owner, 6 Nov 2026: "start building it", after the whole profile area was designed in Figma
(file `rDjGzKKbcqpnzJHCBqXTJv`, page 15; the per-area notes on page 17 and in `docs/figma/`).

Nothing is pushed, merged or deployed. Every commit keeps the gates green: `dart format`, `flutter analyze`,
`dart run tool/check_design_tokens.dart`, `node tool/l10n/unused_keys.js`, `flutter test`.

## Plan

| Phase | What | State |
|---|---|---|
| A | Foundations: `PageHeaderV2` gets `trailing` and `bottom` slots; toasts always at the top (swipe up or tap to close, 2 s, errors 3.5 s, one at a time); PT Sans as the Cyrillic fallback; pinned friends 5; names 40; "About Later" | done |
| B | Tabs, filters and search inside the white header card: Notifications (All / Friends / Capsules / Places as `AppSegmentedTabs`), Friend requests, Add friends, My friends; Add friends pushes like every page (P-08) | done |
| C | Settings on `PageHeaderV2` and the v2 cards (labels, rows, switches, fields); Map data and licenses as a page; username availability; the Delete account warning card | done |
| D | Followers / Following (P-09): the page, the counts open it and wrap (P-01), rules let any signed-in user read the lists | done |
| E | Not-a-friend profile on the postcard; C-01 (a chat's header opens the profile, View profile in the menu); stamps instead of round avatars; the Block and Remove confirms | done |
| F | The smaller items: skeletons while loading (My friends, Notifications, Passport), the empty states as `EmptyStateV2`, the flame without an emoji, the reaction notification without the emoji, request tabs with counts, the Later card centred (P-10), the QR scanner's toast and hint | done (the Block confirm, the counts that wrap and the Places rows belong to D and E) |
| G | Gates, the phone, docs | done (the phone pass below) |

## Decisions applied (owner, 2 and 6 Nov)

- The white header card (surface, bottom corners 25, no shadow) on every page; tabs, filters and search fields
  inside it, under the title.
- Toasts at the top; closable by a swipe up or a tap.
- PT Sans for Cyrillic (`assets/fonts/pt_sans`, OFL); Latin stays Inria Sans.
- Up to 5 pinned friends; names up to 40 characters (also in `firestore.rules`, not deployed).
- Followers and following lists visible to everyone who opens a profile.
- Map data and licenses is a page.

## Backend (not deployed)

- `firestore.rules`: `validName` is 40 characters (was 100); `users/{uid}/followers` and `following` readable by any
  signed-in user (the lists are visible to everyone, owner 2 Nov). Rules tests: 92 pass.

## Before a release

1. Deploy `firestore.rules` (owner's go): until then another person's Followers / Following list is refused in
   production and shows as empty (your own lists work); names stay limited to 40 by the app alone.
2. The owner's look on the phone, page by page, light and dark, in Russian too (PT Sans).

## Open, for the owner

- About Later: the Figma frame still lists Map data and licenses and Open-source licenses there; they now live only on
  the new Map data and licenses page (Settings > Support).
- The map's (i) button still opens the old credits sheet (restyled); it could open the new page instead.
- The not-a-friend profile has no capsules strip: `CapsuleRepository.sharedBy` asks for friends-only capsules too,
  which the rules refuse for a stranger; a public-only query would bring it.
- The Followers rows: "Follow" solid, "Following" outlined (as drawn); on a profile both stay outlined next to the
  solid main button.
- Kept as they are: the Notifications settings row names (the Figma renamed a few); the cache size on Settings home.

## Phone pass (6 Nov, the owner's S20, release build, production account)

Checked: own profile (the counts, 4 pinned + the Pin slot), Followers / Following (own lists), Notifications (the
filters in the header card, Places), Settings home, Email (Google account), Map data and licenses, Edit profile
(Change cover), My friends (search in the card, stamps), a friend's profile, a chat's header opening the profile (C-01),
Add friends, a not-a-friend profile, the streak flame on the map; Russian names and titles in PT Sans. Nothing was sent
from the account (no follow, request or edit).

Found and fixed: the email was empty for a Google sign-in (Firebase keeps it on the provider only); the Password row
cut "Signed in with Google" (now "Google"); a Followers list that cannot be read (another person's, until the rules are
deployed) showed "0 followers" and "nobody": it now keeps the profile's counts and says it could not load;
"Log Out" → "Log out".

## The postcard's animation (owner, 6 Nov: version 1 of the prototypes)

Five animations were drawn as working prototypes on a Claude canvas ("Postcard collapse animations"); the owner
picked version 1, the shared morph. Built in `lib/features/profile/postcard/postcard_morph.dart`: the postcard is the
page's pinned header (`PostcardScaffold`, a `SliverPersistentHeader` whose height is the measured card), and every
part follows the scroll between the card and the strip: the card shrinks with the page, the photo grows to the edges,
the stamp flies along a curve into the strip's corner with a small swing, the name and username slide and shrink into
the strip and turn white, About me and the numbers fade first. Let go in between: it settles on the nearer end
(300 ms). A tap on the strip goes back to the top. The same on a friend's and a not-a-friend profile (their Back
button keeps its place; the strip makes room for it). The old fade-in `ProfilePhotoStrip` is gone. Checked on the
phone: a fling and a slow drag end on the strip; a short drag goes back; pull to open still works.

Fixed after the owner's report (friend page crashed on scroll), found in debug mode on the phone (7488ffa): a short
page could not scroll far enough to fold the postcard, and the settle aimed at an end it could not reach and ran again
every frame (585 times in 10 s). The page now always has room to fold, the settle never aims past the end and never
runs again off its own movement; the strip's words stop at the buttons actually there; the friend capsule strip's
loading cards no longer overflow. A debug tour (own profile, notifications, settings, followers, my friends, a friend,
a not-a-friend, chat, passport) showed no other Flutter errors.

## Log

- 6 Nov: Phase A (31cbdcb), Phase B (b8c0568), Phase F (94c05be) on this branch; C, D and E built in parallel worktrees
  and merged: E (`wt/e-people`, c28c286), D (`wt/d-followers`, 280b986), C (`wt/c-settings`, cf7c383). Gates after
  the merges: format, analyze, tokens, unused strings, ARB check clean; `flutter test` 718 pass (1 skipped); rules
  tests 92 pass.

### Phase C notes

- Every settings page is on `SettingsScaffold` (`PageHeaderV2`, the grey intro line, cards with 16 dp sides, the pill at
  the end); `OptionsSection` / `OptionsSettingsRow` (on `RowV2`) / `OptionsSwitchRow` / `SettingsChoiceRow` carry the
  v2 look, so the map credits sheet changed with them. The old `SettingsRowLayout` is gone.
- Fields: `OptionsFieldCard` holds `OptionsInputField`s (label over the words, a counter under them when there is a
  limit). Name, Username, About me and Password save from the header; Email, Delete account and Complete profile keep a
  full-width `PillV2` after the content (`PillV2` learnt `danger` and `busy`).
- Username looks the name up half a second after the last keystroke: a green check with `settingsUsernameAvailable`,
  or `settingsUsernameTaken` in red (Save off until it changes); the user's own name says nothing.
- Settings > Support has Help, About Later (with the version) and Map data and licenses (`MapDataPage`: the sources,
  Improve this map, Map rendered with MapLibre, Open-source licenses). About Later keeps the logo, the version, Privacy
  policy and Terms of use (the Figma frame still lists the map data and licenses rows there; owner to confirm).
- Delete account: the warning disc is tinted `danger` as in the Figma (not the page background); the `info_outline`
  glyph is a Material placeholder on the token allowlist until the owner draws it. Blocked users and Followers use
  `EmptyStateV2` (2ef5940).
- Not done: the Data and storage row on Settings home does not show the cache size (measuring it is file IO).

## Owner feedback, 3 Dec 2026 (branch fix/profile-feedback)

1. Postcard buttons: 24 dp from the photo's top and side on the card (room around them), easing to 14/20 dp in the
   strip (`PostcardMorph.buttonInset/buttonTop`); they now ride in the header.
2. The fold: everything moves with the page (`PostcardMorph.shrink`, dp) and docks in the strip; the photo rides up and
   widens, the words go under the strip, the stamp lifts first. No settle under a finger (`_pointers`), so a settle
   cut short by a finger settles again when it lets go. The polaroid stamp keeps its caption (bottom-anchored).
3. No About me: `AboutPrompt` is the About bubble in soft green with a pencil.
4. My capsules: a `RowV2` (opens My capsules) and two half-width new-capsule buttons under a hairline.
5. The countries on a postcard open the Passport (a friend's at "You and").
6. The Passport rows' pin is brand green (profile and friend page).
7. Later card: the front sizes the card, the back fills it; turning it no longer changes its size.
8. `FeatureFlags.darkTheme = false`: always light; Appearance lists Light, then Dark and Same as phone as "Soon". The
   dark palette, icons and launch screen stay.
9. Add friends: the search is an icon in the title row; open, it replaces the tabs (Cancel closes it).
10. Pinned on your profile: the five places spread over the whole width, stamps 56 dp.
11. Friend menu: `pin_color.png`, the bell outline / filled with a ringing stroke each side, the black friends icon
    (`my_friends_black.png`, the owner's file), Remove friend in red.
