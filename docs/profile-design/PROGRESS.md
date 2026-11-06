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
| C | Settings on `PageHeaderV2` and the v2 cards (labels, rows, switches, fields); Map data and licenses as a page; username availability; the Delete account warning card | |
| D | Followers / Following (P-09): the page, the counts open it, rules let any signed-in user read the lists | |
| E | Not-a-friend profile on the postcard; C-01 (a chat's header opens the profile, View profile in the menu); stamps instead of round avatars | |
| F | The smaller items: skeletons while loading (My friends, Notifications, Passport), the empty states as `EmptyStateV2`, the flame without an emoji, the reaction notification without the emoji, request tabs with counts, the Later card centred (P-10), the QR scanner's toast and hint | done (the Block confirm, the counts that wrap and the Places rows belong to D and E) |
| G | Gates, the phone, docs | |

## Decisions applied (owner, 2 and 6 Nov)

- The white header card (surface, bottom corners 25, no shadow) on every page; tabs, filters and search fields
  inside it, under the title.
- Toasts at the top; closable by a swipe up or a tap.
- PT Sans for Cyrillic (`assets/fonts/pt_sans`, OFL); Latin stays Inria Sans.
- Up to 5 pinned friends; names up to 40 characters (also in `firestore.rules`, not deployed).
- Followers and following lists visible to everyone who opens a profile.
- Map data and licenses is a page.

## Backend (not deployed)

- `firestore.rules`: `validName` is 40 characters (was 100).

## Log

- 6 Nov: Phase A (31cbdcb), Phase B (b8c0568); C, D and E run in parallel worktrees (`wt/c-settings`, `wt/d-followers`, `wt/e-people`); Phase F.
