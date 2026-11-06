# How to test the profile prototype in Figma

File: https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype · page **15 · Profile and related**
(https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7201-708). The same list is the
"How to test" frame at the top of that page.

Press **Present** (Shift + Space) on the page and pick a flow from the list at the top left. Tap what you would tap
in the app. The prototype's own Back is the arrow in the header.

| Flow | Start frame | What to try |
|---|---|---|
| 1 · Start here: own profile | [7210:5](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7210-5) | Tap the photo: the postcard opens / closes (350 ms). Settings, Notifications, Share buttons. "30 followers" / "20 following". Add friends. Bob's stamp (friend), Chloe's stamp (quick actions card). Pin slot. My friends. Passport. The streak row. All achievements. Tap "My capsules" for the scrolled photo strip. Your stamp (stamp sheet), the bubble (About me editor). |
| 1b · Own profile, scrolled | [7210:998](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7210-998) | Tap the strip to go back to the top. |
| 2 · A friend | [7212:1354](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7212-1354) | Menu (Remove friend, Report), Open chat (stub), Bob's Passport (you and Bob). |
| 2b · Not a friend yet | [7212:1605](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7212-1605) | Add friend, Follow, menu. |
| 2c · Chat header (C-01) | [7215:8718](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7215-8718) | Tap Bob's name: his profile. |
| 3 · Settings | [7213:1629](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7213-1629) | Every row opens its page; Log out and Delete account show their dialogs; the postcard opens Edit profile. Email and Password for a Google account: flows "State · …, Google account". |
| 4 · Edit profile | [7216:12220](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7216-12220) | The stamp (shapes, colours, the rainbow "+" = Any colour), Home town, About me, Your photo (image options, then the toast), Cover photo or the Change cover chip (background options, then the toast). |
| 5 · My friends | [7215:4311](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7215-4311) | Edit (Pin a friend sheet), the More dots (friend menu: Remove friend, Block and its confirm), QR, rows. |
| 6 · Add friends | [7215:13960](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7215-13960) | Requests / Suggested switch, search, Share your card, Scan a code. |
| 7 · Friend requests | [7216:9799](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7216-9799) | Received / Sent switch. |
| 8 · Followers and following | [7216:10676](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7216-10676) | Switch tabs; Follow / Following. |
| 9 · Notifications | [7216:12413](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7216-12413) | All / Friends / Capsules / Places, the friend requests card, rows; drag the first capsule row left for Read / Delete (toast at the top); press and hold it for selection mode, then Delete. |
| 10 · Achievements | [7215:6236](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7215-6236) | The streak row, Explorer (sheet, then the Passport). |
| 11 · Streak | [7215:7761](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7215-7761) | Wait 2.5 s: the 7-day milestone card. |
| 12 · Passport | [7215:10541](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7215-10541) | Tap to turn the pages (cover, photo page, stamps, visas, your year); tap a stamp; tap the Poland visa (its towns). |
| 13 · Later card | [7216:8849](https://www.figma.com/design/rDjGzKKbcqpnzJHCBqXTJv/Later-Prototype?node-id=7216-8849) | Tap the card to turn it over; Copy Link (toast, then it hides). |
| States | flows "State · …" in the list | My friends empty / loading, requests empty, followers empty / loading, notifications empty, passport empty, achievement unlocked. |
| Dark, RU, DE, ES, PL | flows "Dark · own profile", "RU · …", "DE · …", "ES · …", "PL · …" | Every screen also exists in dark (section "Dark theme (every screen)"); RU, DE, ES and PL copies of five screens in "Languages (RU, DE, ES, PL)" (RU and DE of the profile and Settings sit next to them). |

**Components you can play with** (page 3, section "Later v4 · components (code names)"): AppSwitch, AppSegmentedTabs,
UserListTile (Follow ↔ Following), ProfilePostcard (tap the photo).

**Motion spec page** (page 16): four looping flows (streak flame swell, count badge appears, moment card with burst,
card flip).

Not playable in Figma: pull-to-open (tap instead), the strip appearing at a scroll position, the real 3D card flip,
keyframe motion. See BLOCKERS.md.
