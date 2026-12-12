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
| F | By place: My places, one town, places of a month; a place = capsules within 150 m, named by street or district from the phone geocoder and remembered on the phone | done (this commit) |
| G | Today's extras: "Near you", "Then and now" and "Take it again" (camera with the old photo as a guide), the year in squares and its share picture | done |
| H | Gates, dark theme, five languages, the phone side by side with Figma, docs | done |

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
- **Places need nothing from the server (F).** A capsule stores its town only. A place is found on the phone:
  capsules of one town within 150 m of the first of them (`PlacesIndex`); the phone's geocoder is then asked for
  the district, else the street, of each spot, one at a time, and the answers are kept on the phone
  (`PlaceNames`, device preferences), so old capsules get their places with no fill-in on the server. Spots with
  the same name in a town are one place ("Stare Miasto 64"). Until a spot is named it shows its town's name; the
  counts of places settle as names arrive. The geocoder answers in the phone's language and sometimes mixes
  scripts for the same district; that is left as it comes.
- **My places** opens from the pin on the left of the header and closes with the clock there. Towns go nearest
  first when the phone knows where it is, else the ones with the most capsules, and a card offers to turn location
  on. "Near me" is 5 km. "You are here" is the town the geocoder names for the phone, or a capsule within 1.5 km.
- **A town's page** lists its capsules by month; its chips are its named places; rows name the place instead of
  the town. A month whose towns have several places says "20 places in 6 towns", ends its thread with "+N" and
  opens "Where you were in November" from it; a stop of the thread opens the town.
- **The footer** says "N capsules · P places in T towns" once a town has more than one place.
- **"Near you" (G).** A Today card for a place within 1 km of the phone where the user's own open photos are from
  earlier years and none is from this year, the nearest first, three at most: "350 m from you", "You stood here
  2 years ago", "Take it again". It opens a sheet with the place's photo of each year and a dashed square for this
  year; "Show the way" is the map on that capsule, a year's square opens its capsule, and "Take this year's photo"
  opens the camera at once (not only at the place) with the first photo at 35 % over the picture and an "Old photo"
  switch. The guide is not part of the photo taken. A place with a photo from this year has no card.
- **The year's picture (G).** "Share it" on a year's card of Other years opens the picture (sixteen open photos
  spread over the year, the counts, "Later · photos left at places", always light) with one button that sends it as
  a PNG. Waiting capsules are never in it; a year with fewer than four open photos has no "Share it".
- **A long year (H).** On the year's page the month at the top stays as a small pill ("2025 · NOVEMBER") once its
  label has gone under the header. While the page moves, and for a moment after, a rail of the years shows at the
  right (only when the year is longer than a screen and a half): dragging it runs through the whole year with the
  month named in a green bubble beside the finger and a tick at each month; a tap on another year opens it.
- **Checked on the phone (H):** every page in the dark theme (the year's picture stays light paper), and German
  and Russian for length; the words of the "Near you" card and its sheet were shortened where they were cut.
- **The header works as on Notifications (owner, 11 Dec).** Choosing several: the count is the title and "Cancel"
  is on the right; the back arrow, the pin and the grey line stay; "Delete" is a floating bar over the navbar that
  slides in (no red cross, no bin, no hint line). The tabs of the first page and of My places swipe: a sideways
  swipe on the page changes the tab, the pill follows the finger and the new tab slides in from its side. The
  Today strip keeps its own sideways scroll. Not while searching or choosing.
- **No count on the Waiting tab (owner, 11 Dec):** the number is in the label under the tabs.
- **The heart (owner, 11 Dec).** A favourite is one red heart (the outline turns red with its inside; the red is
  drawn on the icon's own line). A tap pops it with a light tick; taking it off dips it. Taken off in a list of
  favourites, the row folds away instead of vanishing, and the toast has "Undo", which puts the heart back.
- **Owner's round of 11 Dec, the rest.** The Undo toast undoes from a tap anywhere on it; an undone favourite
  unfolds back. The map card puts "Opened on" and its day on one line when they fit. No "soonest first" beside
  Waiting; order notes are grey. "See all" rows are black from the left with the arrow at the right edge, as the
  page's other link rows. The Waiting page lists every capsule of a group (no "Show all" inside it); its tabs
  work as on My capsules, without counts, and show only when capsules have more than one kind of lock.
- **Swiping between tabs (11 Dec, every page with these tabs).** Recorded frame by frame on the phone: the old
  tab stayed whole under the finger and was swapped on release, and on long lists the new tab came whole after a
  pause. Now the tab fades as the finger moves (about half where letting go switches) and goes on from there;
  `AppTabSwitcher` runs its own change, started the frame after the new tab is built (that frame took 200 to
  300 ms in debug and swallowed the 250 ms change); the new tab is drawn under the old one from the first frame;
  each tab is its own layer under its cover. A tab no longer moves its neighbours when chosen (bold width kept).
- **Tabs as a pager (owner, 11 Dec: "like other normal apps").** The fade was dropped. `AppTabPager`
  (lib/shared/motion/app_tab_pager.dart) puts the tabs side by side: the pages follow the finger one to one,
  letting go only finishes the slide (past half, or a flick), the pill moves between the tabs as the pages do,
  and a tap on a tab slides the same way. The page's `index` changes when the slide has arrived. Tabs not yet
  seen are built one at a time while the page is idle, so the first swipe to them has no pause. A new swipe
  while the last one is still sliding goes on to the next tab (a fast second swipe used to be lost). Used on My
  capsules, My places, Waiting, Notifications, Followers, Friend requests and Add friends (there the tabs are a
  part of a scrolling list: `AppTabPagerArea` takes the swipe on the whole list). `AppTabSwitcher` and
  `TabSwipe` are gone. On Notifications the rows no longer swipe (owner, 11 Dec: tabs win); reading and
  deleting are behind a hold.
- **Headers' rounded corners (owner, 11 Dec, every page with a header).** A list scrolling up was cut on a
  straight line, with the page's grey in the header's corners. `ExpandedUnderHeader` / `UnderHeader`
  (page_header.dart) clip the page to itself plus the two corners; the lists under a header take
  `clipBehavior: Clip.none`. A new page with a header needs both.
- **The History icon (owner, 11 Dec):** a tap on it in the navbar always shows the tab's first page.
- **To decide with the owner:** the rule for a place (150 m), how a waiting capsule looks, and holding a capsule
  for its menu rather than choosing at once. Not built: landmark names for places.

- **12 Dec (owner, on the phone).** The view change shows a green wave and the pin turns into the clock
  (c7c62d19). The Today cards' lines fit in every language (e04ae348). A Today card that is yours to open
  leads to the map instead of opening in place; a capsule opened today stays in the row with its photo
  ("Opened today"); a press is let go once the finger starts to scroll, app-wide in `AppPressable` (152e000b).
- **The opening moment (owner, 12 Dec: "special, like opening a gift", Figma page 23 D2/D3).** The hold-to-open
  wrapping is replaced by a time capsule: `CapsuleUnseal` (lib/features/capsules/opening/capsule_unseal.dart).
  A steel tube with a screw cap and a brass plate (title, sealed date, town, open date); a tap on the cap
  tips the view down onto it; circles drawn anticlockwise unscrew it one to one (two turns, twelve clicks you
  can feel, turning back allowed); the cap flies off, a scroll tied with twine rises and lies across; pulled
  down it unrolls the photo (let go before 86%: it rolls back a little); confetti, then the usual sheet.
  A screen reader's double tap opens at once; reduced motion skips the flight. No sound yet.
  **To decide with the owner:** clicks per month waited or fixed turns, a shorter moment for short waits,
  sounds, final artwork, the map card showing the photo of a capsule not opened yet.

## Not in this work

- Landmark names for places (needs a places service).
- Changes to how capsules are stored on the server, beyond what F needs.

## 12 Dec, round 3: the owner's list from the phone (Figma page 24, 7406:2)

Drawn as proposals A-F on page 24, the owner chose the same day; built in
`e7d64b4d` (plus `ab78a81e` the held capsule's menu, `f4b174f9` the
passport photo, `42c11985` the Today row's stall).

- **A month** (`MonthPage`): `HistoryScaffold(searchAlways: true)` keeps the
  search field under the title, no search button. `MonthPage.placeChips`:
  the month's towns, or the places of its one town, as `PlaceChips`
  (most capsules first, centred while they fit, swipes when not). It
  replaced `MonthThread` and `MonthPlacesSheet` (the "+1" counted wrongly:
  two districts of one town showed as one stop and "+1"). A held chip:
  `PlaceMenuSheet` (a `ProfileSheet`). The first page uses the same chips.
- **A town** (`TownPage`): with more than two named places the header has
  All, one place (the chosen one, else the biggest) and "Other places N"
  that opens `TownPlacesSheet`. The owner changed the drawing: one place,
  not two. No search inside that sheet yet.
- **A year** (`YearPage`): the owner dropped the drawn row of month letters:
  no chips at all; the months are a rail at the right edge with its own
  room beside the squares (a touch or a drag goes to that month, named
  beside the finger). The title has a chevron and lists the years in a
  plain menu (`PageHeaderV2.onTitleTap`).
- **Other months** (`MonthGrid`): only months with capsules; the empty ones
  up to today are one line ("No capsules: January, February").
- **Other years**: one card a year (`_YearCard`): squares, the last one
  "+N", green "Open 2025", Share twice (round button and a line). The
  shared picture (`YearPicture`) has the logo and "Get Later".
- **Today is never empty** (`TodayStrip`): the streak card first when it
  ends tonight, else an invitation when nothing was left today; today's
  capsule once left; the next waiting capsule last. Texts are short on
  purpose: a card is 168 dp wide.

Checked by pictures (`flutter test tool/dev/history_render_test.dart`
writes build/history/*.png) and by the tests; not seen on the phone (it
runs the owner's account on production).

Open: what the owner finds "old" about the town page's header; a search
inside "Other places" for towns with dozens of places.

