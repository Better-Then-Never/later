# Passport rework: what to build (Figma page 19, file rDjGzKKbcqpnzJHCBqXTJv)

Owner's choices (3 Dec 2026): direction A "Real booklet", entry E2 (full size from the start), palette P2
(light paper), cover V2 (crest + name + counts), one stamp shape and ink per country, a first-visit date per
town, new stamp = sound + haptic, share = one page as an image. The page must match the frames below and feel
premium. All numbers are dp inside a 360 x 800 frame; the page is 328 x 596 at (16, 108).

## Frames

| What | Node |
|---|---|
| Closed cover, full size (V2) | 7309:269 |
| Data page (P2) | 7304:953 |
| Stamps page (per-country styles) | 7306:385 |
| Visa page (layout; drawn in P1) | 7294:4 |
| Year | 7306:275 |
| You and a friend | 7306:3 |
| Tap a stamp: sheet | 7306:143 |
| Empty stamps page (drawn in P1) | 7294:213 |
| Ways in (rows 1-5) | section 7308:13 |
| E2 storyboard | 7304:366 … 7304:528 |

## Screen

- Background `#F6F6F6` (the app's page grey). No header. Back and share: white 44 dp circles at (16, 48) and
  (300, 48), soft shadow. Dots at y 716 (6 dp, current dark, others `#DAD4C4`), hint at y 736, 13 pt `#6E6E6E`.
- Hints: cover "Tap or swipe to open"; data page "Tilt: the laminate shines · swipe to turn"; stamps "Tap a
  stamp · swipe to turn"; visas "Tap a visa to see its towns"; empty "Your passport grows a page at a time".
- Year page: a soft green pill "Share this page" (136 x 36 at y 712, `rgba(86,201,46,.22)`, text `#2F8A16`
  14 bold) above the dots (dots at 760).

## Page (paper)

- Paper `#FBFAF6`, corners 3 (left) / 12 (right). Two page edges behind: `#EEEBE3`, 0.5 border `#DAD4C4`,
  radius 10, offset (+1.5, +1.5) and (+3, +3).
- Binding shade: 20 wide, black 14 % → 0.
- Micro-lines: 292 x 9.6 at (18, 7.2) and (18, 579.2), hairline `#DAD4C4`.
- Label: (26, 24), Inria Sans Bold 8, tracking 2.4, `#5E553F` 80 %. Perforated number: 21.84 x 13.52 at
  (288, 22).

## Cover V2 (7309:276)

- `#1E4A2D`, corners 5.2 (left) / 20.8 (right). Page block behind: `#EEEBE3`, radius 18.2, offset (+6.5, +6.5),
  328 x 593.4.
- Spine: 20.8 wide, black 30 % → 0. Blind emboss line: inset 15.62, radius 13, 1 px `#C9A44C` at 35 %.
- Crest (pin + globe): 130.16 square at (98.92, 119.2) (the SVG overflows 5.4 % above).
- LATER: Inria Serif Bold 41.65, tracking 14.16, centred, top 278; foil gradient 171°: `#96732D` 0 %,
  `#F0D896` 37.5 %, `#C9A44C` 83 %.
- PASSPORT: Inria Sans Bold 14.3, tracking 6.59, `#C9A44C`, top 337.9.
- Holder: Inria Sans Bold 14.3, tracking 4.3, top 476.25. Totals: 11.06, tracking 3.32, 70 %, top 502.3.
- Chip symbol: 39.05 x 26.03 at (144.48, 536.13).
- Light sweep: 118.8° white 0 → 12 % at 35 % → 0 at 45.8 %; moves with tilt.

## Data page (7304:961)

- "LATER" Inria Serif Bold 12, tracking 3.6 at (26, 22); "PASSPORT · PASZPORT" 7.5, tracking 1.2 at (96, 26).
- Laminate: 304 x 330 at (12, 46), radius 10, 1 px white border, white 25 % + holo gradient 132.6°:
  pink `#FFAAD2` 0 → 20 % at 25 %, blue `#96E6FF` 24 % at 41.7 %, yellow `#FFF096` 20 % at 58.3 %, 0 at 83.3 %.
- Photo 104 x 134 at (26, 62), radius 3, border `#DAD4C4`. Ghost photo 40 x 52 at (264, 214), 28 %.
- Fields from x 146: label 7.5 / tracking 1.05 / 80 % at y 60, 88, 116, 144, 172; value Courier Prime Bold 14,
  9 below its label.
- Hairline 220 x 0.6 at (26, 220). Numbers: labels at y 230, x 26 / 102 / 178; values Courier Prime Bold 22 at
  y 240, two digits ("01").
- "HOLDER'S SIGNATURE" at (26, 292); signature Caveat Bold 32 `#203C8C`, −4°, at (30, 293); line 150 x 0.6 at
  (26, 348).
- First-country stamp: 110 round, +12°, box at (169, 332).
- MRZ: Space Mono 11.4, line height 19, at (18, 500).

## Stamps (7306:393)

Opacity 86 %. Text Inria Sans Bold in the country's ink. Outer line 3, inner 1.
- Ring (Poland, `#2F8A16`): 122 (or 112); inner ring inset 7; date 13.42 centred; town along the top arc,
  capsules along the bottom arc.
- Double ring (Italy, `#D0342C`): the ring plus a third ring inset 11.
- Oval (Spain, `#DE780A`): 160 x 95, inner inset 6; town 15.08 (tracking .6) top 28.7, date 9.28 top 48.6,
  capsules 9.28 top 60.6.
- Octagon (Türkiye, `#342E21`): 116, inner inset 8; town 13.92 top 42.7, date 8.7 top 60, capsules 8.7 top 71.4.
- Ticket (Georgia, `#1E68C4`): 150.8 x 81.2, radius 20, 3 px; inner dashed, inset 5, radius 17; town 16.24 top
  9.3, date 9.28 top 29.6, capsules top 42.1.
- Slots (box left, top, lean): Warszawa (3, 48, +8°) 122; Kraków (184, 48, −7°) 112; Roma (26, 173, −10°) 122;
  Napoli (176, 206, +6°) 112; Barcelona (6, 352, +5°); İstanbul (192, 318, −8°); Tbilisi (81, 466, +8°).

## Visa (7294:43), two per page at y 44 and 318 (scaled from a 304-wide page: x 12, 280 x 190)

- Radius 8, border 0.8 ink, shadow 0 1 3 black 12 %; fill white 60 % + ink 10 % → 2 % at 146°.
- Band: 26 wide, ink 88 %; "VISA · ITALIA" white 9, tracking 2.7, rotated −90°, in the band's lower half.
- Micro-lines 212 x 29 at (33, 7.7). Name Inria Serif Bold 28 ink at (35, 39). "ITALY · IT" 8.5, tracking 1.87,
  `#5E553F` at (37, 73).
- Fields: labels 7 / tracking .98 at y 93 and 123, x 35 and 149; values Courier Prime Bold 13, 9 below.
- Holo strip: 20 wide at x 251, full height: pink 35 %, blue 40 %, yellow 35 %, violet `#BEA0FF` 35 %.
- MRZ Space Mono 8.5 at (35, 167).
- Its towns' stamps pressed across the lower edge (100 round at (26, 179), −10°; a second at (130, 206), +6°).

## Year (7306:283)

- Micro-lines band 268 x 49 at (30, 56.5) behind "2026": Inria Serif Bold 72, centred, top 34. "A YEAR IN
  LATER" 9, tracking 3.6, top 122.
- Columns at y 158: FIRST VISIT x 46, COUNTRY x 118, TOWNS x 222, CAPS x 272 (7.5, tracking 1.05).
- Rows every 30 from y 176: country mark 16 at x 22; Courier Prime Bold 12.5: date x 46, name (in ink) x 118,
  towns x 232, capsules x 280; row line 282 x 0.8 at x 22, 22 below the row top.
- Exit stamp: 236 x 124, +6°, box at (33, 352); 3 px `#2F8A16` radius 6, inner 1 px inset 5 radius 3; "2026"
  Inria Serif Bold 32 top 10; three lines 9.5, tracking .76 at 50, 62.8, 75.7.
- "MOST CAPSULES IN ONE TOWN" at (26, 512); value Courier Prime Bold 13 at (26, 522).

## You and a friend (7306:11)

- Label "YOU & BOB". Two photos 76 x 92, 4 px border `#DAD4C4`, radius 3, shadow 0 2 6 black 15 %: yours at
  (60, 46) +4°, theirs at (186, 41) −4°; "&" Caveat Bold 34 `#5E553F` at (150, 72).
- "3 COUNTRIES IN COMMON" Courier Prime Bold 13, centred, top 150.
- "YOU" at (26, 176), friend at (186, 176) (8, tracking 2.4). Divider 0.8 x 380 at (164, 188).
- Per country, every 124 from y 192: mark 14 at (26, +2), name Inria Serif Bold 15 ink at (46, 0); stamps 66
  wide: yours at x 13 (+6°) and 90 (−6°, 7 higher), theirs at x 180 (−5°) and 244 (+5°), 26 below the name;
  "both: Warszawa" Caveat Bold 16 `#5E553F`, +3°, at (195, −2).

## Stamp sheet (7306:245)

ProfileSheet style: preview card `#F2F2F2` radius 20, 136 tall: the stamp 108 at +6°, town 22 bold at (140,
26), "Italia · first visit 02 May 2026" 14 `#6E6E6E` at y 58 (176 wide), "4 capsules there now" 14 bold
`#2F8A16` at y 98. Tiles 160 x 104: "See on map" (pin), "Open capsules" (two stacked cards).

## Empty stamps page (7294:223)

Ghost stamp: dashed ring 140 at 35 % with an inner ring 120 at 25 %, centred at y 166; "YOUR FIRST / STAMP" 12
bold, tracking 2.4, 45 %, inside it. Text 17 bold `#342E21`, 240 wide, top 270: "Leave a capsule in a town and
its stamp is pressed right here."; 14 `#5E553F`, 220 wide, top 330: "Every town gets its own stamp. Every
country gets a visa."; button `#56C92E` 180 x 44 radius 22 "Leave a capsule" at y 392.

## Motion

- Press the cover: 0–120 ms it lifts 4 dp, the shadow deepens, light haptic.
- Cover opens: 480 ms, 3D around the LEFT spine, the free edge comes TOWARD the viewer (grows), then away to
  the left; emphasized curve; medium haptic when it lies flat.
- Pages: the page follows the finger around the spine; released past 40 % it finishes in 320 ms, else it
  springs back; light tick per page. Riffle (several pages): 60 ms each (40 ms going back).
- Tilt (±10°): the cover's light sweep, the laminate's holo and the visas' strips slide. Still phone: still.
- New stamp: the page opens with its slot empty (dashed outline); at 450 ms the stamp drops 1.4x → 1x over
  180 ms; on contact a thud sound + medium haptic; the ink spreads (blur 2 → 0) over 240 ms; a small
  handwritten "new!" stays beside it.
- Tap a stamp: 220 ms it lifts and straightens, the sheet slides up under it.
- Ways in: always a pushed page. The closed passport grows out of what was tapped (container transform,
  ~450 ms, emphasized) while the screen behind fades to the page grey; then the buttons fade in (150 ms).
  From a friend's row: the cover is theirs; tapping it turns the cover and riffles to You & them. From the
  new-stamp moment or an achievement: opens already open on that town's page.
- Back: pages riffle to the first, the cover closes (320 ms), the buttons fade (100 ms), it shrinks back
  into where it came from (450 ms).

## How it is checked

- `flutter test tool/dev/passport_render_test.dart` renders every page with the real fonts and the frames'
  sample data to `build/passport/*.png`; compare them side by side with the frames' screenshots (3 Dec: cover,
  data page, stamps, visas, year, You and a friend, the stamp sheet and the empty page match).
- On a phone (debug): record the screen while opening from the postcard's countries and from the Places card,
  opening the cover, turning pages, going back; step through the frames. The stamp landing can be opened
  without leaving a capsule by pushing `WorldPage.route(uid, focusTown: <a town>)` through the VM service.
- `test/features/passport_test.dart` (pages, turning, loading, back, the flight), `passport_feel_test.dart`
  (tilt, sound), `passport_data_test.dart`, `stamps_test.dart`, the `new_stamp_moment` golden.

## Not live yet

- A first-visit date per town needs `updateCapsuleStats` deployed and `tools/admin/recount-world.js` run
  (commit a9b43d4; waiting for the owner's OK). Until then a town shows its own date only when it is its
  country's only town; others show the country's name in the middle of the stamp.
