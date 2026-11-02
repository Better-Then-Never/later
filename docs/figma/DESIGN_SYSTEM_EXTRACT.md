# Design system extract (from code)

What the app really uses today, read from the code on `design/figma-profile-flow`
(2026-11-02), for building the Figma library. Source of truth for each table is
named in its heading. Hex is `#RRGGBB`; a second figure is the alpha (opacity)
when it is not 100 %.

## 1. Colours

### 1.1 AppColors (`lib/core/theme/app_colors.dart`): the same in light and dark

| Token | Hex | Alpha | Role |
|---|---|---|---|
| brandGreen | #56C92E | | Brand, solid pills, switches, selected tab, progress |
| placeYellow | #FFD900 | | Place chip |
| danger | #FD4140 | | Destructive text/buttons (Log out, Block, Delete) |
| capsuleRed | #F84038 | | Capsule/pin colour; stamp paper "red" |
| capsuleBlue | #38A8F8 | | Capsule/pin colour; stamp paper "blue" |
| capsuleGreen | #50C028 | | Capsule/pin colour |
| capsuleYellow | #F8C830 | | Capsule/pin colour |
| capsuleOrange | #F09038 | | Capsule/pin colour; stamp paper "orange" |
| capsulePurple | #C038E8 | | Capsule/pin colour |
| materialRed | #F44336 | | CountBadge default fill; gradient pair |
| redAccent | #FF5252 | | Gradient pair |
| errorPopup | #FF5757 | | Error toast fill |
| infoBlue | #2196F3 | | Info toast fill; verified badge; gradient pair |
| viewProfileBlue | #3690FF | | Gradient pair (legacy "view profile" blue) |
| neutralButton | #6C757D | | Neutral button |
| pendingYellow | #FDDB07 | | Pending request |
| warningOrange | #FF9800 | | Gradient pair, warnings |
| passportPaper | #F3EBD6 | | Passport page; stamp paper "paper" |
| passportInk | #5E553F | | Passport ink; Polaroid caption on light paper |
| passportCover | #1E4A2D | | Passport leather; stamp paper "forest" |
| passportText | #000000 | | Passport text |
| passportShadow | #000000 | 18 % (0x2E) | Passport shadow |
| onAccent | #FFFFFF | | Text/icons on green, red, blue |
| mapGroundLight | #F3F3F0 | | Map ground before tiles (light), splash |
| mapGroundDark | #1B1B1B | | Map ground before tiles (dark) |
| onMedia | #FFFFFF | | Text/icons over photos |
| onMediaMuted | #FFFFFF | 70 % (0xB3) | Secondary text over photos |
| mediaScrim | #000000 | 45 % (0x73) | Veil over photos |
| mediaScrimStrong | #000000 | 87 % (0xDD) | Strong veil (camera) |
| mediaBlack | #000000 | | Black; stamp paper "black"; stamp shadow colour |
| mediaShade | #000000 | 47 % (0x78) | Shade over profile background placeholder; header shadow |
| infoBlue600 | #1E88E5 | | Text on info cards |
| infoBlue700 | #1976D2 | | Text on info cards; gradient pair |

### 1.2 AppPalette (`lib/core/theme/app_palette.dart`): light and dark

31 colour fields (plus `brightness`). Dark in use = `darkCharcoal` (D-03). Two
other dark candidates (`darkForest`, `darkSlate`) stay in code, selectable with
`--dart-define=DARK_PALETTE=forest|slate`; not shipped.

| Field | Light | Dark (charcoal, shipped) | Role |
|---|---|---|---|
| background | #F6F6F6 | #141414 | Page background |
| backgroundAlt | #F5F5F5 | #141414 | Settings/creation pages |
| surface | #FFFFFF | #212121 | Cards, headers, nav pill, dialogs, sheets |
| surfaceMuted | #EAEAEA | #2C2C2C | Search bars, grey pills, nested menus |
| pill | #D9D9D9 85 % | #3A3A3A | Grey pill |
| divider | #D3D3D3 | #353535 | Dividers, v2 sheet handle |
| cardBorder | #000000 0 % | #FFFFFF 8 % | Card hairline (dark only) |
| skeleton | #E0E0E0 | #2E2E2E | Skeletons, image placeholders |
| emptyAvatar | #DFDFDF | #3A3A3A | Empty avatar |
| emptyBackground | #BBBBBB | #4A4A4A | Empty background |
| textPrimary | #000000 | #F4F4F4 | Main text |
| textSecondary | #5E5E5E | #B4B4B4 | Secondary text, group labels |
| textTertiary | #6A6A6A | #A6A6A6 | |
| textMuted | #757575 | #9A9A9A | Row values, empty-state subtitle |
| textFaint | #000000 54 % | #FFFFFF 60 % | |
| icon | #000000 | #F4F4F4 | Code-drawn glyphs, tinted icons |
| iconMuted | #9E9E9E | #8C8C8C | |
| disabled | #BDBDBD | #5C5C5C | Switch off track, old sheet handle |
| selectedHighlight | #BBDEFB | #1D3A5C | Selected row |
| unreadHighlight | #E3F2FD | #17283A | Unread notification |
| selectedCapsule | #67CFFF 39 % | #67CFFF 33 % | Selected capsule |
| infoCardFill | #2196F3 10 % | #2196F3 15 % | Info card |
| infoCardBorder | #2196F3 30 % | #2196F3 40 % | Info card edge |
| toastNeutral | #424242 | #3A3A3A | Neutral toast |
| accentText | #2F8A16 | #7FD95A | Green words (4.5:1) |
| accentSoft | #56C92E 30 % | #56C92E 30 % | Soft green fill (soft pill, own reaction) |
| scrim | #000000 50 % | #000000 70 % | Behind sheets/cards/menus |
| shadowCard | #000000 12 % | #000000 40 % | Card shadow, page edge shadow |
| shadowRaised | #000000 26 % | #000000 55 % | Raised/menu shadow |
| shadowHeader | #000000 47 % | #000000 63 % | Header shadow |

Theme (`app_theme.dart`): Material 3, `ColorScheme.fromSeed(Colors.green)`,
`NoSplash` and transparent highlight everywhere. Dark also sets scaffold =
background, canvas = surface, divider. Light does not set
`scaffoldBackgroundColor` (pages paint their own background).

### 1.3 Person colours (`user_placeholder.dart`, `UserGradient.of(uid)`)

FNV-1a 32-bit hash of the uid. Pair = `hash % 8`; direction = `(hash >> 8) % 4`
picks the start corner (TL, TR, BR, BL), end is the opposite corner.

| # | From | To |
|---|---|---|
| 0 | brandGreen #56C92E | infoBlue #2196F3 |
| 1 | viewProfileBlue #3690FF | brandGreen #56C92E |
| 2 | warningOrange #FF9800 | materialRed #F44336 |
| 3 | placeYellow #FFD900 | warningOrange #FF9800 |
| 4 | brandGreen #56C92E | placeYellow #FFD900 |
| 5 | infoBlue700 #1976D2 | brandGreen #56C92E |
| 6 | redAccent #FF5252 | warningOrange #FF9800 |
| 7 | infoBlue #2196F3 | infoBlue700 #1976D2 |

## 2. Typography

### 2.1 Fonts (`pubspec.yaml`, `assets/fonts/inria_sans/`)

| Family name in code | Registered asset | Weight / style |
|---|---|---|
| `Irina` (`kAppFontFamily`) | InriaSans-Regular.ttf | 400 normal |
| | InriaSans-Bold.ttf | 700 normal |
| | InriaSans-Italic.ttf | 400 italic |

- In the folder but **not registered**: InriaSans-Light.ttf, InriaSans-LightItalic.ttf,
  InriaSans-BoldItalic.ttf. Bold italic is synthesised; 300 is never used.
- Weights used in code: bold x175, normal x13, w500 x4, w600 x1, w700 x1, w900 x1.
  w500 renders as Regular and w600/w900 as Bold (only 400/700 exist).
- **Cyrillic: none.** cmap of all six files: 420 code points each, 0 in
  U+0400-04FF; Latin Extended-A 127 (Polish ł, German ß, Spanish ñ covered).
  Russian falls back to the phone's system font (`font_warmup.dart` says so and
  warms that fallback). Backlog G-02 "Cyrillic font close to Inria Sans" is
  `LIKELY_OPEN`: Figma should either pick a Cyrillic companion or mock Russian
  in Roboto (Android fallback) to show the real result.

### 2.2 AppTextStyles (`app_text_styles.dart`): all family `Irina`, no `height` set (font default)

| Style | Size | Weight | Letter spacing | Colour | Uses in lib |
|---|---|---|---|---|---|
| body | 14 | 400 | | caller | 112 (usually `.copyWith`) |
| authHeading | 40 | 700 | -1 | | 1 |
| authSubheading | 16 | 500 (renders 400) | 0.1 | | 1 |
| buttonLarge | 32 | 700 | | onAccent | 1 |
| dialogTitle | 25 | 700 | | | 0 (unused) |
| modalOption | 17 | 700 | | | 0 (unused) |
| sectionTitle | 18 | 700 | | | 13 |
| pill | 50 | 700 | | onAccent | 0 (unused) |
| pageTitle(ctx) | 4 % of screen height | 700 | | textPrimary | 12 |
| pageDescription(ctx) | 1.7 % of screen height | 700 | | textSecondary | 0 (unused) |
| listName(ctx) | 4.5 % of screen width | 700 | | textPrimary | 3 |

### 2.3 De facto type scale (literal `fontSize:` counts across lib)

13 (58), 16 (52+6), 14 (41), 12 (24), 15 (22), 18 (16), 17 (14), 20 (8), 26 (7),
11 (6), 24 (4), 9 / 12.5 (3), 50 / 40 / 34 / 32 / 25 (2), 64 / 28 / 9.5 / 8.5 / 8 (1),
plus screen-relative sizes in older widgets (settings rows 4.5 % width, empty
state 4.8 % / 3.3 % width, `listName`, `pageTitle`). Line heights set inline:
1 (pills, badges, initials), 1.1 (PageHeaderV2), 1.2 (GroupLabelV2), 1.25 (RowV2),
1.3 (about text).

Proposed Figma text styles from what v2 components use: Title 26/1.1 bold,
Section 18 bold, Row 16/1.25, Row subtitle 13/1.25, Body 14, Pill M 15/1 bold,
Pill S 13/1 bold, Group label 12/1.2 bold +0.96 caps, Toast 16 bold, Badge 0.6 x size bold.

## 3. Spacing, radii, shadows, sizes (`app_dimens.dart`)

### 3.1 AppSpacing

| xxs | xs | s | m | l | xl | xxl |
|---|---|---|---|---|---|---|
| 2 | 4 | 8 | 12 | 16 | 20 | 24 |

### 3.2 AppRadii (and radii used directly by components)

| Token | Value | | Component radii in code | Value |
|---|---|---|---|---|
| xl | 30 | | AppSheets.radius (cards, edge sheets, ConfirmDialog, OptionsMenu) | 25 |
| l (`lCircular`) | 25 | | PageHeader / PageHeaderV2 bottom corners | 25 |
| m | 20 | | CardV2 | 20 (AppRadii.m) |
| thumbnail | 17 | | AnchoredMenu | 18 |
| header | 16 | | Stamp-sheet option tile | 16 |
| card15 | 15 | | Postcard photo | 14 |
| s | 12 | | UserSquareAvatar default | 12 |
| xs | 10 | | Popup toast | 10 |
| xxs | 8 | | Friend-stamp skeleton | 6 |
| checkbox | 5 | | Achievement progress bar | 5 |
| | | | Sheet handle 36x4 | 2 |
| | | | Pills, badges, segmented tab | height / 2 (tab 25) |

### 3.3 AppShadows

| Token | Colour | Blur | Spread | Offset (x,y) |
|---|---|---|---|---|
| card | palette.shadowCard | 9 | 1 | 0,4 |
| softCard | palette.shadowCard | 16 | 1 | 0,6 |
| raised | palette.shadowRaised | 10 | 0 | 0,4 |
| mapInfo | palette.shadowRaised | 8 | 0 | 0,0 |
| header (both themes) | mediaShade #000 47 % | 20 | 15 | 0,6 |
| (inline) popup toast | #000 20 % | 8 | 0 | 0,4 |
| (inline) stamp paper | `canvas.drawShadow` black, elevation 3 (ProfileStamp) / 2 (UserStamp) | | | |
| (inline) page edge on push | 12 dp linear gradient shadowCard 0 % to 100 % at the left edge | | | |

`BoxDecorations.whiteCard`: surface, radius 25, `card` shadow, plus a
`cardBorder` hairline in dark. `greyCard`: surfaceMuted radius 25.
(`CardV2` uses the same shadow but **no dark hairline**.)

### 3.4 AppSizes, AppDurations, fixed control sizes

| Name | Value |
|---|---|
| AppSizes.mapControl / mapControlGap | 44 / 10 |
| AppDurations.toastShort / toastLong | 2000 ms / 3000 ms |
| Minimum tap target (D-24) | 44 x 44 (DefaultIconButton, PageHeader row, SettingsRowLayout) |
| PageHeader title / row | 32 / 44 |
| AppSheets.cardWidth | 264 |
| AppSheetRoute max width / top gap | 560 / status bar + 23 |

## 4. Motion (`lib/core/theme/app_motion.dart`)

Reduced motion (`MediaQuery.disableAnimations`) turns every one of these off
(`AppMotion.of` returns zero). Rule in code: no page-wide or row opacity (Impeller
cost); fades are done with `TintPainter` (a cover in the background/scrim colour
whose alpha follows the animation).

### 4.1 Durations

| Token | ms | Meaning | Used in (files) |
|---|---|---|---|
| quick | 100 | press, icon swap | app_motion_widgets (AppPressable), camera_page, capsule_wrap |
| fast | 150 | fades, cross-fades | AppFadeSwitcher, anchored_menu, app_network_image, app_routes, app_sheets (AppearWithKeyboard), page_header (action row switch), stamp_sheet tile, tab_stack, help_page, chat_page, message_input, nested_menu, map_filter_sheet, maplibre_groups, selected_pin, camera, adjust_photo, capsule_social_panel, capsule_submit_button, group_friends_picker |
| standard | 200 | state change | AppPageRoute/AppCardRoute/edge sheet reverse, DragToClose spring-back, AppEnter, app_segmented_tabs, count_badge, postcard_scaffold strip, share_profile_page dots, passport_book dots, navbar_widget, photo_viewer, capsule_list_tile, capsule_wrap, chat_page, message_input, nested_menu, map_compass, maplibre_groups, open_date_calendar, group_motion, help_page, adjust_photo |
| emphasized | 250 | size, sheets, pages | AppPageRoute/AppCardRoute/AppSheetRoute/edge sheet forward, page_header AnimatedSize, moment_toast drop, new_stamp_moment delay before land, photo_viewer, capsule_detail_dialog, capsule_submit_button, map_page, maplibre_map_view, group_motion |
| slow | 300 | toasts, scroll-to | popup_notification in/out, appearance_crossfade, notifications_page selection bar, passport_book page turn, streak_flame (x4 = 1200), chat_page, typing_label, voice_recorder_bar, map_credits_control, maplibre_map_view, capsule_submit_button, group_motion |
| reveal | 350 | larger reveals | reaction_burst, profile_postcard photo height, share_profile_page card flip, achievement_mark ring, achievement_sheet bar, permission_gate_page, camera_page, maplibre_map_view |
| holdToOpen | 950 | hold to unwrap a capsule | capsule_wrap |
| holdWindBack | 320 | ring winds back when let go | capsule_wrap |
| tear | 640 | wrapping tears open | capsule_wrap |
| stampLand | 280 | new passport stamp lands | new_stamp_moment |

### 4.2 Curves (cubic-bezier x1,y1,x2,y2)

| Token | Flutter | cubic-bezier | Used in (files) |
|---|---|---|---|
| enter | Curves.easeOut | 0, 0, 0.58, 1 | AppPressable release, AppFadeSwitcher in, AppEnter, AppCardRoute fade (no-rise), anchored_menu fade, popup in, moment_toast drop, count_badge, tab_stack, postcard strip, reaction_burst grow, achievement ring/bar, app_network_image, page_header switch in, permission_gate, chat, message_input, capsule_list_tile, map files |
| exit | Curves.easeIn | 0.42, 0, 1, 1 | AppPressable press, AppFadeSwitcher out, AppCardRoute/AppSheetRoute reverse, DragToClose spring-back, popup out, page_header switch out, photo_viewer, chat, message_input, capsule_list_tile, map files |
| standardCurve | Curves.easeInOut | 0.42, 0, 0.58, 1 | AppPageRoute + edge sheet reverse, app_segmented_tabs, appearance_crossfade, notifications_page, passport dots, reaction_burst settle, help_page, chat, message_input, open_date_calendar, capsule files, map_filter_sheet, camera |
| emphasizedCurve | Curves.fastOutSlowIn | 0.4, 0, 0.2, 1 | AppPageRoute forward, AppCardRoute rise, AppSheetRoute rise, edge sheet forward, page_header AnimatedSize, profile_postcard, share_profile_page flip, passport_book page turn, navbar_widget, nested_menu, photo_viewer, chat, capsule_submit_button, map files |
| emphasizedCurve.flipped | Cubic flipped | 0.8, 0, 0.6, 1 | AppSheetRoute closing back into its thumbnail |
| tearCurve | Cubic(0.2, 0.7, 0.2, 1) | 0.2, 0.7, 0.2, 1 | capsule_wrap tear |
| pressedScale | 0.97 | (scale) | AppPressable |

Other curves in code (map, outside the profile flow): group_motion `settle`
Cubic(0.34, 1.3, 0.64, 1) and `pop` Cubic(0.34, 1.56, 0.64, 1); marker_choreography
overshoot Cubic(0.34, 1.56, 0.64, 1), easeOutCubic (0.215, 0.61, 0.355, 1),
easeInOutCubic (0.645, 0.045, 0.355, 1); map_zoom_visuals Cubic(0.42, 0, 0.58, 1).

### 4.3 Transition recipes (exact values)

| Recipe | File | In | Out | Detail |
|---|---|---|---|---|
| Page push (horizontal) `appRoute` / `AppPageRoute` | lib/app/router/app_page_route.dart | 250 ms, fastOutSlowIn; new page x 100 % to 0 | 200 ms, easeInOut | Page below slides 0 to -25 % x and is dimmed by scrim x 0.36 (light) / x 0.9 (dark) via TintPainter; 12 dp gradient edge shadow; no opacity |
| Page push (vertical) `appSheetRoute` | same | 250 ms fastOutSlowIn; y 100 % to 0 | 200 ms easeInOut | Page below stays, dimmed by the same scrim (camera, Add friends) |
| Back swipe | same | | | Starts in a 24 dp strip at the left edge; follows the finger linearly; pops if velocity > 1 width/s, or value < 0.5 and not flung back (< -1) |
| Centred card `showCenteredSheet` / `AppCardRoute` (ConfirmDialog, showChoiceMenu, menus) | lib/shared/widgets/app_sheets.dart | 250 ms; translateY from 60 % of screen height to 0, fastOutSlowIn; scrim fades in | 200 ms, easeIn | No scale, no fade (the doc comment's "settles from 96 %" is stale). Width 264, radius 25, surface |
| Card on keyboard `showOnKeyboard` | same | fade, easeOut, 250 ms (route) + AppearWithKeyboard fade 150 ms once the keyboard starts rising (or after 700 ms) | | Bottom aligned |
| Edge sheet `showEdgeSheet` + `EdgeSheet` | same | 250 ms fastOutSlowIn | 200 ms easeInOut | Material modal bottom sheet, transparent bg, scrim barrier; EdgeSheet = background colour, top radius 25, handle 36x4 r2 (disabled grey; `.v2` divider grey, 8 top / 8 bottom) |
| Sheet from thumbnail `AppSheetRoute` (opened capsule) | same | 250 ms fastOutSlowIn; rises from below, or grows out of `SheetOrigin`; surface fades in over first 30 % (Interval 0-0.3) | 200 ms easeIn, or 250 ms flipped fastOutSlowIn back into thumbnail | Max width 560, top gap status bar + 23 |
| Drag to close (cards, AppSheetRoute) | same | | | Follows drag down; closes past 1/3 height or > 700 px/s; else springs back 200 ms easeIn |
| SheetList pull-to-close | same | | | Overscroll past 64 dp at the top closes the sheet |
| Anchored menu `showAnchoredMenu` | lib/shared/widgets/anchored_menu.dart | 150 ms fade, easeOut | | Surface, radius 18, raised shadow, rows 44 dp, 16 dp text, padding 6 vertical / 16 horizontal; danger rows red |
| Toast `PopupNotificationService` | lib/shared/widgets/popup/* | 300 ms, slide + fade, easeOut | 300 ms, slide + fade, easeIn | top: y -100 % to 0 (exit to -100 %); center: +30 % to 0 (exit to -30 %); bottom: +100 % to 0. Default 2000 ms, top offset 50 + status bar, bottom offset 20 + nav bar, margin 16, padding 16x12, radius 10, icon 20, text 16 bold. Uses FadeTransition (opacity) |
| AppPressable | lib/shared/motion/app_motion_widgets.dart | scale 1 to 0.97 in 100 ms easeIn on pointer down | back to 1 in 100 ms easeOut | Listener only; disabled under reduced motion |
| AppFadeSwitcher (loading/content/empty) | same | 150 ms easeOut | 150 ms easeIn | Stack, top-centre, no resize |
| AppEnter (row arrives) | same | 200 ms easeOut; y +15 % to 0 and background-colour cover 100 % to 0 % | | Optional `delay` |
| Stagger `AppStaggerScope` / `AppStaggerItem` | same | AppEnter with delay = 35 ms x index (max 10 rows, then all at 350 ms) | | Only rows built within 600 ms of the list appearing animate |
| Tab switch `TabStack` | lib/app/shell/tab_stack.dart | 150 ms easeOut; rise 6 dp + background cover fades | | |
| Theme / language / text-size change | lib/app/appearance/appearance_crossfade.dart | 300 ms easeInOut cross-fade from a still of the old screen | | |
| PageHeader | lib/shared/widgets/page_header.dart | AnimatedSize 250 ms fastOutSlowIn; action row AnimatedSwitcher 150 ms easeOut/easeIn | | |
| CountBadge appear | lib/shared/widgets/count_badge.dart | scale 0 to 1, 200 ms easeOut | | |
| AppSegmentedTabs selection | lib/shared/widgets/app_segmented_tabs.dart | 200 ms easeInOut fill + text style | | |
| AppNetworkImage | lib/shared/widgets/app_network_image.dart | photo fades in over skeleton 150 ms easeOut | | |
| IdleFloat (empty states) | lib/shared/motion/idle_float.dart | 2 sine breaths of 2400 ms (4800 total), +-4 dp, then rests | | |
| ReactionBurst | lib/shared/motion/reaction_burst.dart | 350 ms: scale 1 to 1.35 (40 %, easeOut) then 1.35 to 1 (60 %, easeInOut); 6 dots at 30+60n deg travel 0.45 to 0.95 x size (easeOut), radius 3.0 to 0.8, alpha 1 to 0 | | Colour default brandGreen |
| StreakFlame | lib/features/achievements/streak_flame.dart | 1200 ms, scale 1 + 0.18 x sin^2(2 pi t) (two swells), bottom-anchored | | Greyed = luminance colour matrix |
| MomentToast (achievement / streak) | lib/features/achievements/moment_toast.dart | 250 ms easeOut, y -160 % to 0; then badge ReactionBurst | reverse 250 ms | Stays 4000 ms; 500 ms gap between moments; swipe up dismisses, tap opens achievements |
| New stamp moment | lib/features/stamps/new_stamp_moment.dart | waits 250 ms, then 280 ms: scale 1.4 to 0.96 (first 70 %, easeIn) then 0.96 to 1 (easeOut); rotate 8 deg + wobble sin(2 pi t)(1-t) x 0.05 rad; opacity 0.55 + 0.35 t; medium haptic at the end | | Uses Opacity |
| Postcard photo open | lib/features/profile/postcard/profile_postcard.dart | photo height 200 to 294, 350 ms fastOutSlowIn | | |
| Postcard sticky strip | postcard_scaffold.dart | opacity 200 ms easeOut | | |
| Share card flip | lib/features/profile/share/share_profile_page.dart | rotateY 0 to pi, 350 ms fastOutSlowIn, perspective 0.0012, side swaps at 50 % | | Page dots 6 to 16 dp wide, 200 ms |
| Passport page turn | lib/features/passport/passport_book.dart | animateToPage 300 ms fastOutSlowIn | | Dots 6 to 16 dp, 200 ms easeInOut |
| Achievement ring / bar | achievement_mark.dart, achievement_sheet.dart | progress 0 to value, 350 ms easeOut | | Bar 10 dp, radius 5 |
| Stamp-sheet tile select | lib/features/profile/stamp/stamp_sheet.dart | 150 ms: brandGreen 12 % fill + 2 dp green border, radius 16 | | |

## 5. Shared components (`lib/shared/widgets/**`)

### 5.1 v2 family (the target look)

| Component | File | Parameters | Spec / states |
|---|---|---|---|
| CardV2 | v2/card_v2.dart | child, padding | surface, radius 20, `card` shadow, clip; no dark hairline |
| CardV2Rows | v2/card_v2.dart | children, indent = 58 | CardV2 with 1 dp divider lines starting at `indent` |
| GroupLabelV2 | v2/card_v2.dart | text, trailing | caps, 12/1.2 bold, +0.96, textSecondary, padding 4,8,4,8 |
| SectionTitleV2 | v2/card_v2.dart | text | centred 18 bold textPrimary, padding top 16 bottom 8 |
| RowV2 | v2/card_v2.dart | title, onTap, iconPath, leading, subtitle, value, trailing, tint, danger, arrow = true | min height 52, padding 16,8,12,8; icon 28; gap 14; title 16/1.25 (danger = red); subtitle 13/1.25 textSecondary; value 16 textMuted max 150 wide; arrow `goHere` 20 when tappable |
| PillV2 | pill_v2.dart | label, onTap, kind (solid / soft / outline), size (small / medium) | small 28 h, 12 pad, 13 bold; medium 36 h, 16 pad, 15 bold; solid = brandGreen + white; soft = accentSoft + accentText; outline = 1.5 accentText border; onTap null = static status; AppPressable |
| PageHeaderV2 | page_header.dart | title, onBack, backLabel | surface, bottom radius 25, top = status bar + 6, bottom 10; row 44; title 26/1.1 bold, side padding 60, scales down; back `goBack` 34 in 44 target at left 11 |
| AppRadio | app_radio.dart | on, size = 20 | grey ring, or 2 dp green ring + green dot |
| SheetHandle / `.v2` | app_sheets.dart | | 36x4 r2; disabled grey (8/4 pad) or divider grey (8/8 pad) |

### 5.2 Older family (still on most profile sub-pages)

| Component | File | Parameters | Spec / states |
|---|---|---|---|
| PageHeader | page_header.dart | mainText, description, leadingButton, trailingButton, searchBar, actionButtonsRow | surface, bottom radius 25, top = status bar + 8; title 32 bold scaled down, side padding 17 % width with buttons else 16; buttons at 16 from edges; description 14 bold textSecondary; search bar and action row 4 % side padding |
| OptionsSection | options/options_section.dart | title, footer, children | caps title 4.5 % width; white card 92 % width; footer grey |
| OptionsSwitchRow | options/options_section.dart | title, subtitle, value, onChanged (null = disabled), withDivider | AppSwitch trailing |
| AppSwitch | options/options_section.dart | value, onChanged, compact | on: white thumb, brandGreen track; off: white thumb, disabled track; no outline |
| OptionsSettingsRow | options/options_settings_row.dart | title, subtitle, trailing, leadingIconPath, tintLeadingIcon, isLast, withDivider, onTap, navigateTo, minVerticalPadding = 6 | icon 9 % width; title 4.5 % width; `isLast` makes the title red (used as "danger") |
| SettingsRowLayout | options/settings_row_layout.dart | title, subtitle, leading, trailing, onTap, padding, verticalPadding = 10 | min height 44; title bodyLarge 13; subtitle 12 onSurfaceVariant |
| OptionsInputField | options/options_input_field.dart | controller, hintText, obscureText, keyboardType, autofillHints, textInputAction, onSubmitted | 92 % width, 50 h, radius 25, surface, card shadow |
| OptionsMenu / Item / Divider / Title | options_menu.dart | Item: text, onPressed, textColor, trailing, isFirst, isLast | card 264 wide, radius 25; item 37 h, 17 bold, 32 side padding; divider 2 dp; title 25 bold green + 1 dp green rule |
| showChoiceMenu | options_menu.dart | title, choices (MenuChoice value/label/trailing), selected | OptionsMenu in a centred card; selected label green |
| ConfirmDialog.show | confirm_dialog.dart | title, message, confirmText, cancelText, onConfirm, onCancel, confirmButtonColor (default danger) | 264 wide, radius 25; title 16 bold; message 14 textSecondary; button 160x40 r25; text Cancel 16 bold |
| DefaultGreenButton | buttons/default_green_button.dart | onTap, text, isLoading, width, height, textFontSize = 30, padding, destructive | radius 25; green (or danger); loading = 24 dp white spinner |
| DefaultButtonWithIcon | buttons/default_button_with_icon.dart | onTap, width, height, assetPath, text, textFontSize, decoration, textFontWeight, iconSize = 32 | radius 25 |
| DefaultIconButton | buttons/default_icon_button.dart | onTap, size, assetPath, child, opacity, contentPadding, semanticLabel | 44x44 min tap area |
| DefaultTextButton | buttons/default_text_button.dart | onTap, text, size (16), contentPadding, style | |
| GoBackButton | buttons/go_back_button.dart | | `goBack` icon |
| DefaultSearchBar | default_search_bar.dart | controller, trailingButton, hintText, color, searchFocusNode, onChanged | radius 25, icon 24, text 17 |
| AppSegmentedTabs | app_segmented_tabs.dart | labels, selected, onChanged | pill padding 16x8, radius 25, 14 (bold when selected); selected brandGreen + white, others transparent + textPrimary; 6 dp extra tap margin (44 target) |
| CountBadge | count_badge.dart | count, size = 20, color = materialRed, semanticsLabel | 0 = nothing; 1-9 circle; >9 pill with 0.3 x size side padding; >99 "99+"; text 0.6 x size bold white |
| DefaultEmptyInboxInfo (empty / error) | default_empty_inbox_info.dart | message, subtitle, assetPath, actionText, onAction | icon 72 with IdleFloat; title 4.8 % width bold; subtitle 3.3 % width textMuted; optional small green button (Retry) |
| LaterLoadingBar | later_loading_bar.dart | assetPath (logo gif), width/height 150, message, messageSpacing, messageStyle (18) | the animated logo |
| WhiteCircularProgressIndicator | white_circular_progress_indicator.dart | size 16, strokeWidth 2 | white |
| AppNetworkImage | app_network_image.dart | url, fit, cacheWidth, placeholder | loading: skeleton box; error: skeleton + picture icon; loaded: fades in 150 ms |
| PhotoViewer | photo_viewer.dart | url, frames, frameDelay 300, heroTag, aspect, fromRadius 20 | pinch/double-tap zoom, drag down to close |
| ProfilePageDivider | profile_page_divider.dart | width, thickness 1, color | |
| DefaultText | default_text.dart | text, color, fontWeight, fontSize (14), textAlign, padding, height, maxLines, overflow | |
| SystemBarFade | system_bar_fade.dart | extra = 32, color | page colour behind Android nav bar: top edge 24 dp smoothstep to 70 %, bottom 80 % |
| ShadowTopOverlay, SplashLogo, PinMark, LoopMark, LoopPicture, capsule/* (CapsuleAuthorRow 24 dp picture, CapsulePlaceChip yellow, CroppedPhoto) | | | capsule / map widgets, outside the profile flow |
| PopupNotificationService | popup/popup_notification_service.dart | show(message, backgroundColor = toastNeutral, textColor, iconColor, icon, duration 2 s, position top/center/bottom, topOffset 50, bottomOffset 20); showSuccess (brandGreen, check_circle); showError (errorPopup, error); showInfo (infoBlue, info) | one toast at a time (overlay entry replaced) |

### 5.3 Skeletons (loading states)

| Skeleton | File | Shape |
|---|---|---|
| UserRowSkeleton | user/user_row_skeleton.dart | circle 14 % width + bars 30 % x 4 % and 20 % x 3 % width, 3 % gap, skeleton colour |
| Friends card `_Skeleton` | features/profile/widgets/profile_friends_card.dart | stamp-sized squares, radius 6 |
| Messages `_Skeleton` | features/messages/messages_page.dart | (messages tab) |
| Image loading | AppNetworkImage, UserProfileImage, UserBackgroundImage | flat skeleton colour box |

## 6. People: avatars, placeholders, stamps (`lib/shared/widgets/user/`)

| Widget | Params | Rule |
|---|---|---|
| UserProfileImage | userId, small = true | photo (256 px thumb when small) via ProfileImageCache; while resolving: skeleton colour; none: UserPlaceholder |
| UserPlaceholder | userId | UserGradient (section 1.3) + first letter of name, bold white, 0.42 x shortest side, height 1; no letter until the name is known |
| UserBackgroundImage / BackgroundPlaceholder | userId | photo, or UserGradient under mediaShade (#000 47 %) |
| UserRoundAvatar | userId, radius | circle; `listRadius(w)` = min(7 % of width, 27) |
| UserSquareAvatar | userId, size, borderRadius = 12 | small thumb when size <= 96 |
| UserRoundedBackgroundImage | userId, height = 270 | bottom radius 25 |
| UserListTile | uid, name, username, screenWidth, onTap, trailing | round avatar; name 4.5 % width; username 4 % width textSecondary |
| UserNameAndUsername | userId, textAlign, nameFontSize 32, usernameFontSize 22, colours, weights, showCounts | verified badge after name |
| VerifiedName | uid, name, style, maxLines | badge infoBlue, 0.85 x font size |
| UserAboutLine / AboutText | userId / text, color | 15/1.3 textSecondary |
| UserStamp | userId, size, tilt = 0, small = true, elevation = 2 | ProfileStamp with the user's stamp style; photo decoded at 3 x size; caption = first name lower-case (Polaroid); initial only once resolved |
| ProfileStamp | style, size, photo, initial, caption, tilt (deg), elevation = 3 | see below |

**ProfileStamp (`profile_stamp.dart`, model `lib/data/models/profile_stamp.dart`).**
Stored as `stampShape` / `stampColor` on `users/{uid}`; unknown values read as
Classic / White. No photo: window filled brandGreen 22 % over white with the
initial in brandGreen bold, 0.42 x window width (not the UserGradient used by
round avatars).

| Shape | Size (w x h) | Paper outline | Perforation | Photo window (x, y, w, h as fraction of width) |
|---|---|---|---|---|
| classic (default) | w x w | rectangle | holes d 0.075w every 0.095w on all edges | 0.11, 0.11, 0.78, 0.78; radius 2 |
| rounded | w x w | radius 0.16w | holes d 0.07w every 0.1w, corners kept clear (inset 1.1 x radius) | 0.11, 0.11, 0.78, 0.78; radius 0.096w |
| round | w x w | circle | 31 holes d 0.075w around | 0.11, 0.11, 0.78, 0.78; oval |
| soft | w x w | radius 0.24w | none | 0.07, 0.07, 0.86, 0.86; radius 0.18w |
| ticket | w x w | radius 0.08w, half-circle notches r 0.1w mid left/right | none | 0.15, 0.09, 0.7, 0.82; radius 0.05w |
| polaroid | w x 1.18w | radius 0.03w | none | 0.07, 0.07, 0.86, 0.86; square; caption at y 0.94w, sides 0.09w, italic max(9, 0.12w), passportInk on light paper (lum > 0.4) else white |

| Paper colour (order offered) | Hex |
|---|---|
| white (default) | #FFFFFF |
| paper | #F3EBD6 |
| green | #56C92E |
| yellow | #FFD900 |
| orange | #F09038 |
| red | #F84038 |
| blue | #38A8F8 |
| forest | #1E4A2D |
| black | #000000 |
| any | `#RRGGBB` from the Any colour sheet |

## 7. Icons and image assets

All icons are **PNG rasters** (no SVG, no vector); hand-drawn, black ink in
light. Dark mode swaps `assets/icons/X` for `assets/icons_dark/X` at load time
(`ThemedAssetBundle`, generated by `tool/make_dark_icons.dart`) when a variant
exists: 60 of 72 have one; the 12 without are white-on-photo icons or not
theme-sensitive. Typed names in `lib/core/assets/app_assets.dart` (`AppIcons`);
`AppIcons.shareWhite` points at `icons_dark/profile/share_black.png`.

Other assets: `assets/animations/later_logo_loading.gif` (320x314, 1116 KB,
LaterLoadingBar), `assets/images/later_logo.png` (launcher/splash),
`assets/achievements/` (only `.gitkeep`; achievement symbols are drawn in code),
`assets/map/style_light.json` / `style_dark.json`.

72 icons under `assets/icons/**`:

| File | Type | Pixels | KB | Dark variant | AppIcons name |
|---|---|---|---|---|---|
| auth/facebook.png | png | 512x512 | 8.2 | yes | authFacebook |
| auth/google.png | png | 443x451 | 5.3 | yes | authGoogle |
| auth/password_hidden.png | png | 190x190 | 11.5 | yes | authPasswordHidden |
| auth/password_shown.png | png | 205x205 | 11.1 | yes | authPasswordShown |
| camera/back_white.png | png | 297x274 | 4.7 | no | cameraBack |
| camera/camera_full.png | png | 280x234 | 14.8 | yes | cameraFull |
| camera/flash_off.png | png | 174x234 | 13.9 | no | cameraFlashOff |
| camera/flash_on.png | png | 152x227 | 9.3 | no | cameraFlashOn |
| camera/shutter.png | png | 508x461 | 171.1 | yes | cameraShutter |
| camera/switch_camera.png | png | 264x264 | 21.0 | no | cameraSwitch |
| capsule/close.png | png | 119x119 | 2.9 | yes | capsuleClose |
| capsule/favorites.png | png | 350x350 | 16.2 | yes | capsuleFavorites |
| capsule/location.png | png | 119x119 | 2.6 | yes | capsuleLocation |
| capsule/microphone.png | png | 467x467 | 16.7 | yes | capsuleMicrophone |
| capsule/pin_blue.png | png | 321x321 | 18.9 | yes | capsulePin(colour) |
| capsule/pin_color.png | png | 177x177 | 7.1 | yes | capsulePinColor |
| capsule/pin_green.png | png | 296x296 | 18.8 | yes | capsulePin(colour) |
| capsule/pin_orange.png | png | 315x315 | 18.6 | yes | capsulePin(colour) |
| capsule/pin_purple.png | png | 297x297 | 18.8 | yes | capsulePin(colour) |
| capsule/pin_red.png | png | 310x310 | 17.1 | yes | capsulePin(colour) |
| capsule/pin_yellow.png | png | 311x311 | 18.6 | yes | capsulePin(colour) |
| capsule/privacy.png | png | 119x119 | 3.3 | yes | capsulePrivacy |
| capsule/send_arrow.png | png | 145x114 | 5.6 | yes | capsuleSendArrow |
| capsule/timer.png | png | 150x150 | 7.1 | yes | capsuleTimer |
| friends/delete_reset.png | png | 119x119 | 5.0 | yes | friendsDeleteReset |
| friends/friend_book.png | png | 279x279 | 16.2 | yes | friendsBook |
| friends/friend_request.png | png | 306x306 | 15.8 | yes | friendsRequest |
| friends/friend_request_page.png | png | 376x256 | 34.3 | yes | friendsRequestPage |
| friends/look_for.png | png | 275x275 | 12.3 | yes | friendsLookFor |
| friends/pending.png | png | 144x144 | 9.9 | yes | friendsPending |
| friends/qr_scan.png | png | 381x381 | 20.2 | yes | friendsQrScan |
| history/filter.png | png | 84x84 | 1.4 | yes | historyFilter |
| history/sort.png | png | 116x116 | 1.5 | yes | historySort |
| map/pin_blue.png | png | 463x463 | 56.0 | yes | mapPin(colour) |
| map/pin_green.png | png | 438x438 | 57.5 | yes | mapPin(colour) |
| map/pin_orange.png | png | 438x438 | 48.0 | yes | mapPin(colour) |
| map/pin_purple.png | png | 439x439 | 57.2 | yes | mapPin(colour) |
| map/pin_red.png | png | 457x457 | 59.8 | yes | mapPin(colour) |
| map/pin_user.png | png | 669x669 | 33.9 | yes | mapPinUser |
| map/pin_yellow.png | png | 466x466 | 54.5 | yes | mapPin(colour) |
| messages/chat_menu.png | png | 432x616 | 74.8 | yes | messagesChatMenu |
| messages/new_message.png | png | 144x144 | 1.6 | yes | messagesNew |
| messages/send.png | png | 432x616 | 59.0 | no | messagesSend |
| navbar/add.png | png | 400x363 | 98.9 | yes | navbarAdd |
| navbar/history.png | png | 427x429 | 45.2 | yes | navbarHistory |
| navbar/map.png | png | 459x395 | 156.6 | yes | navbarMap |
| navbar/messages.png | png | 403x352 | 54.1 | yes | navbarMessages |
| navbar/profile.png | png | 414x424 | 58.6 | yes | navbarProfile |
| profile/add_friend.png | png | 345x345 | 31.9 | yes | profileAddFriend |
| profile/background_placeholder.png | png | 600x300 | 1.0 | no | profileBackgroundPlaceholder |
| profile/choose_background.png | png | 538x538 | 40.1 | yes | profileChooseBackground |
| profile/choose_photo.png | png | 606x606 | 35.2 | yes | profileChoosePhoto |
| profile/done.png | png | 221x221 | 10.2 | yes | profileDone |
| profile/friend_search.png | png | 367x375 | 24.9 | yes | profileFriendSearch |
| profile/go_back.png | png | 297x274 | 5.5 | yes | goBack |
| profile/go_back_circle.png | png | 340x340 | 20.0 | no | goBackCircle |
| profile/go_back_white.png | png | 297x274 | 4.7 | no | goBackWhite |
| profile/go_here.png | png | 297x274 | 5.5 | yes | goHere |
| profile/my_capsules.png | png | 449x449 | 26.0 | yes | profileMyCapsules |
| profile/my_friends.png | png | 377x377 | 41.1 | yes | profileMyFriends |
| profile/no_photo.png | png | 342x342 | 41.2 | yes | profileNoPhoto |
| profile/notifications.png | png | 407x392 | 29.2 | no | notifications |
| profile/notifications_black.png | png | 516x587 | 27.1 | yes | notificationsBlack |
| profile/notifications_black_full.png | png | 516x587 | 19.0 | yes | notificationsBlackFull |
| profile/open_menu.png | png | 340x340 | 27.4 | no | openMenu |
| profile/reply.png | png | 512x512 | 13.3 | yes | reply |
| profile/send_capsule.png | png | 323x323 | 25.5 | yes | sendCapsule |
| profile/send_message.png | png | 403x352 | 55.4 | yes | sendMessage |
| profile/settings.png | png | 438x430 | 41.6 | no | settings |
| profile/share.png | png | 407x392 | 25.3 | no | share |
| profile/share_black.png | png | 409x409 | 11.6 | yes | shareBlack (dark file also = shareWhite) |
| profile/write_new_message.png | png | 257x257 | 14.4 | yes | profileWriteNewMessage |

## 8. Inconsistencies worth settling in Figma

1. No Cyrillic in Inria Sans (G-02 open); three font files shipped but not registered; w500/w600/w900 in code have no matching file.
2. Radius drift: 25 (sheets, cards, headers, buttons), 20 (CardV2), 18 (anchored menu), 16, 14, 12, 10 (toast); AppRadii tokens are rarely referenced by the v2 widgets.
3. Two avatar placeholder rules: round avatars use the per-person gradient; stamps use flat soft green with a green initial.
4. Two component generations side by side: v2 (CardV2/RowV2/PillV2/PageHeaderV2, fixed sizes) and older options/settings rows with screen-relative font sizes (4.5 % width) and `isLast` meaning red; 4 AppTextStyles are unused and `pageTitle` (4 % height) disagrees with PageHeader's fixed 32.
5. Motion rule "no opacity" is broken in a few places (toast FadeTransition, new-stamp Opacity, anchored menu fade); the AppCardRoute doc still mentions a 96 % scale the code no longer does; CardV2 lacks the dark-mode hairline that `whiteCard` has.
