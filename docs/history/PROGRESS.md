# My capsules (History) redesign: plan and progress

Branch `feature/history-redesign` (from `main` at `363cb8b`). Owner, 7 Dec 2026: "start implementing everything in
the real app step by step, plan and then proceed with building". The design is Figma file `rDjGzKKbcqpnzJHCBqXTJv`,
page "22 · History, the full page (7 Dec)" (`7357:2`), sections 1 to 9.

Nothing is pushed, merged or deployed. Every commit keeps the gates green: `dart format`, `flutter analyze`,
`dart run tool/check_design_tokens.dart`, `node tool/l10n/unused_keys.js`, `flutter test`.

## Plan

| Phase | What | State |
|---|---|---|
| A | Data, no pixels: `HistoryIndex` (months, years, waiting and its order, towns of a month, lock kind and state of a capsule), the controller's chip and the new filters (state, how it opens, made alone or with friends), unit tests | done `fba4cfa` |
| B | The row and the square: `HistoryCapsuleRow` (square photo by the capsule's crop, wrapped square, map piece, state line in the map card's words, pin, heart), `CapsuleSquare`, the loop mark, uploading | done `eff0d42` |
| C | The main page: header (places pin, search behind an icon, filter with its dot, chips All / Waiting / Opened / Favourites), Today (opens today with hold to open, on this day), Waiting block, the two newest months with the thread of towns, "Other months" dropdown, "The whole of the year", "Other years", the footer; loading, empty, error, nothing matches | done (this commit), see notes |
| D | Inner pages: one month, all waiting, the whole year, other years, the month and year picker | |
| E | Search results, sort and filter sheet, filter chips, the hold menu and its kinds, choosing several, delete, toasts | |
| F | By place: My places, one town, places of a month; a place = capsules within 150 m, named by street or district from the phone geocoder (needs a one-time fill-in for old capsules) | |
| G | Today's extras: "Near you", "Then and now" and "Take it again" (camera with the old photo as a guide), the year in squares and its share picture | |
| H | Gates, dark theme, five languages, the phone side by side with Figma, docs | |

Each phase is one or more commits and leaves the app working: until C lands the old page stays.

## Decisions taken while building

- **The rows' words are the map card's.** State lines reuse the map card's strings ("Opens in 12d 4h", "Be there to
  open", "Opens on 1 Jan 2027, here", "Ready to open", "You're here", "Yours to open", "Opened yesterday"). A capsule
  that opened more than a day ago says "Open · Friends": its opening day is already in the grey line.
- **A narrow phone.** On 360 dp the two grey and black lines of a row do not fit as drawn for 411 dp: each line picks
  the longest wording that fits (first the year goes, then who can see it, then the day it opens).
- **The two months on the main page are the newest year's.** A month of an older year is reached through "Other
  years", not laid out under this year's.
- **The existing empty, no-match and error wording is kept** (already in five languages), in the new card with its
  action ("Create a capsule", "Reset", "Try again"; the store can now read the list again).
- **Title:** "My capsules" (was "My Capsules" in English).
- **C leaves for later phases:** the places pin in the header (F), "Near you" and "Then and now" cards (G), the
  designed sort and filter sheet and the hold menu (E; for now one menu with sort and filters, and holding a capsule
  starts choosing as before, with the count and Delete in the header), the designed inner pages (D; for now plain
  lists by day, by month and by how soon).
- **Removed:** `CapsuleListTile` and its countdown, `OnThisDayStrip`, the old selection bar, `CapsuleListSkeleton`,
  and the strings only they used.

## Not in this work

- Landmark names for places (needs a places service).
- Changes to how capsules are stored on the server, beyond what F needs.
