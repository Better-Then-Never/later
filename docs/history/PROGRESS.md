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
| C | The main page: header (places pin, search behind an icon, filter with its dot, chips All / Waiting / Opened / Favourites), Today (opens today with hold to open, on this day), Waiting block, the two newest months with the thread of towns, "Other months" dropdown, "The whole of the year", "Other years", the footer; loading, empty, error, nothing matches | done `1efbd1e`, see notes |
| D | Inner pages: one month, all waiting, the whole year, other years, the month and year picker | done (this commit, with E) |
| E | Search results, sort and filter sheet, filter chips, the hold menu and its kinds, choosing several, delete, toasts | done (this commit, with D) |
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
- **C left for later phases:** the places pin in the header (F), "Near you" and "Then and now" cards (G); the sort
  and filter sheet, the hold menu and the inner pages came in D and E (below).
- **Removed:** `CapsuleListTile` and its countdown, `OnThisDayStrip`, the old selection bar, `CapsuleListSkeleton`,
  and the strings only they used.
- **One frame for every page (D and E).** `HistoryScaffold` gives each page under My capsules the same header
  (title, grey line, chips), the search that drops in where the chips are, the sort and filter sheet, the hold menu
  and choosing several. Each page searches and filters its own capsules (a month's page looks in that month).
- **The pages open inside the tab**, so the navbar stays as drawn. The tab has its own navigator; the system Back
  closes its pages one by one while the tab is shown. Sheets, dialogs and toasts go over the navbar.
- **Holding a capsule opens its menu** (show on the map, favourite, share, choose several, delete). A waiting capsule
  has no Share; one still being sent only "Choose several" and "Delete"; a friend's capsule says "Leave this
  capsule". While choosing several, a hold or a tap chooses.
- **"Newest" in the sheet is the page as it is**: it turns the sort off, so the months stay. The sheet changes a
  draft; "Show N capsules" puts it on the page; "Reset" clears the draft.
- **The colour chip is the pin and the colour's name** ("Green" with a green pin), not "Green pin": the phrase does
  not survive the other four languages' genders.
- **Days in a row are one group on a month's page** ("28 to 30 November · Zegrze, Warszawa"); a day without a capsule
  starts a new group. The label names two towns, then "+N".
- **The Waiting page's chips** show only the kinds of lock some capsule has. A group shows two rows and "Show all N"
  opens it in place. "Nearest first" needs the phone's location; without it the group keeps the list's order.
- **The year page** counts towns where the design says places (places come in F). Its chips keep one month.
- **Other years:** the "year in squares" card shows eight photos spread over the year; its line about sharing and
  "Share it" come with the share picture in G.
- **The bin is drawn in code** (no such icon in the app's set), in the icons' rounded stroke.
- **Chosen rows are light green** (the palette's `selectedCapsule` was light blue).
- **Left for H:** the fast scroll of the year page (the sticky month, the year rail), and the thread's taps (a town
  and "+N" open the place pages of F).

## Not in this work

- Landmark names for places (needs a places service).
- Changes to how capsules are stored on the server, beyond what F needs.
