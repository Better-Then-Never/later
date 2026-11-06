# Profile flow in Figma: report (2 Nov 2026)

Design only. No app code was changed (branch `design/figma-profile-flow`, docs only).
File `rDjGzKKbcqpnzJHCBqXTJv` ("Later Prototype", the owner's existing file, as chosen), page **15 · Profile and
related**. Foundation: Profile v4 (the postcard and stamps the owner approved on 1–2 Nov and released as v0.0.38), not
the older pre-widget profile (owner's choice when asked).

## What exists

| Page | Content |
|---|---|
| 0 · Cover and Index | cover and the index of pages and docs |
| 1 · Foundations | existing Color (Light / Dark), Primitives, Sizes; NEW Motion (durations, scale) and Typography (font sizes) variable collections; text and effect styles; G-02 Cyrillic font board |
| 3 · Components | NEW section "Later v4 · components (code names)": 31 components with variants, properties and descriptions pointing at the code (SystemStatusBar, PageHeaderV2, SectionTitleV2, GroupLabelV2, AppSwitch, CountBadge, RowV2, SwitchRowV2, AppSegmentedTabs, NavbarWidget, PillV2, DefaultSearchBar, AchievementMark, Facepile, ProfileStamp, PostcardIconButton, StampSpeechBubble, UserListTile, EdgeSheetHeader, OptionsMenuItem, ConfirmDialog, PopupToast, SkeletonRow, EmptyState, MomentToast, ProfilePostcard, ProfilePhotoStrip, ProfileCapsulesCard, ProfileAddFriendsRow, ProfileFriendsCard, ProfilePlacesCard, AchievementsPanel) |
| 15 · Profile and related | How to test, Navigation map, sections Own profile, Other user profile, Settings, Friends and requests, Followers and following, Gamification, Share, Notifications, Edit and customize, Dark theme (every screen), Languages (RU, DE, ES, PL) |
| 16 · Motion spec | motion tokens table, 22 transition recipes, a playground of four looping flows |
| 17 · Redlines and notes | per area, what changes against the app today; new strings; open questions |

**Screens:** 85 light English frames (31 screens of the flow map plus their states, sheets, dialogs and the new
pages), 85 dark copies (every one), 20 language copies (own profile, Settings home, Friend requests, Notification
settings, Achievements; each in Russian with PT Sans, German, Spanish and Polish). 190 frames.

**New pages and states** (not in the app today): Followers / Following (P-09), Map data and licenses, the
not-a-friend profile in the postcard style, the chat header entry (C-01, stub), Achievement sheet with real goals,
Streak milestone moment, Passport visas / visa sheet / your year / you and a friend / empty, Later card back,
loading skeletons and empty states for every list, Notifications Capsules and Places filters, swipe a row to Read or
Delete (with toasts), the Block confirm, the cover (background picture) options with their toast, Email and Password
for a Google account.

## Prototype

- **Wired**: every light frame has interactions or a Back; no dead ends; no broken destinations (read back with the
  Plugin API). Navigation uses the code's motion: page push from the right 250 ms cubic-bezier(0.4, 0, 0.2, 1);
  sheets and dialogs Smart Animate 250 ms; switches and tabs Smart Animate 200 ms ease-in-out; postcard open/close
  350 ms; card flip 350 ms; page turns slide 300 ms.
- **Start points**: 27 flows (one per area, the states, dark and language samples). States that no tap reaches
  (empty, loading) are start points.
- **Interactive components**: AppSwitch, AppSegmentedTabs, UserListTile Follow / Following and Accept, ProfilePostcard.
- **Coverage**: 31 screens in the flow map; all designed; all wired. Stubs: map tab, My capsules tab, camera /
  capsule creation, chat, system share sheet, system pickers, OS settings, browser and mail, login after log out.

## Verification

- Every frame was screenshotted while it was built and fixed (alignment, clipping, cut text); the language copies
  found three cut strings (German header and request rows, Russian streak line): RowV2 and UserListTile text now
  wraps; long titles shrink.
- `get_design_context` on ProfileAddFriendsRow: clean auto layout, colours resolve to the variables
  (`var(--color/bg/surface)` …), the effect style comes through as Later/Card, component descriptions point at the
  code. The structure is implementable.
- Tokens: 94 % of solid fills in the frames are bound to variables (2,822 of 3,000). The rest are intentional: scrims
  (black 40 %, the alpha variables rendered wrongly), the colour picker's sample colours, the grain on the passport
  leather. Light and dark resolve. Fonts: Inria Sans, PT Sans (Russian), Material Icons (placeholders); no fallback.
- `get_motion_context`: not used, there are no keyframe animations (they cannot be authored, see BLOCKERS.md).

## Owner rules applied

P-01 counts wrap · P-02 section labels · P-03 superseded by Profile v4, no emoji · P-04 badges centred · P-05 one
switch · P-06 names 16 / lines 14 · P-07 one list row · P-08 Add friends as a page · P-09 follower lists · P-10 Later
card centred · S-01 the owner's share icon · C-01 chat header opens the profile · G-01 placeholders listed · G-02 PT
Sans proposed and used for Russian · the white header card on every page · one sheet and card system · dark and five-language
care (RU, DE drawn).

## Not done

- Keyframe animations and MP4 previews (tool limit, BLOCKERS.md).
- The phone pass for every state in light and dark (the phone is the owner's own); states come from the code.
- Drawn on 6 Nov (all of the earlier "not drawn" list, light and dark, wired): the Visa sheet, Your year page,
  Notifications Capsules / Places filter states, swipe-to-read (Read / Delete with their toasts), the Block confirm,
  the cover image options and toast, Google variants of Email and Password, Spanish and Polish copies of the five
  language screens (strings from the ARBs; the few missing ones translated by hand, listed on the redlines page).
- Only the Poland visa opens the visa sheet; the other visas are the same sheet with other towns.
- People invented for lists (requests, suggestions): Ida Novak, Jan Kowalski, Lena Hoff and others, design only.

## Owner decisions (2 Nov 2026)

- Russian font: PT Sans for Cyrillic (G-02).
- Pinned friends: up to 5 (the app allows 3 today).
- Followers and following lists: visible to everyone who opens a profile.
- The white header card (bg/surface, bottom corners 25, no shadow) stays on every page; added to all 136 page
  headers in the design.
- Tabs and filters (Received / Sent, Requests / Suggested, Followers / Following, All / Friends / Capsules / Places)
  sit inside the white header card, under the page title; the content starts 12 dp below the card. Moved in all 30
  frames that have them (light, dark, RU, DE).
- Map data and licenses: a page.
- Names: at most 40 characters.
- Search fields (My friends, Add friends): inside the white header card too, under the title and the tabs (6 Nov);
  moved in 20 frames.

- Toasts (the short message after an action): always at the top, under the status bar; slide down 300 ms; stay 2 s
  (3.5 s for errors); swipe up or tap to dismiss; a new one replaces the old. In the prototype: the "Link copied" and
  "Profile picture updated" toasts can be swiped up or tapped away and leave by themselves after 2 s.
