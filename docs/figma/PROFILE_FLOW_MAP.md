# Profile flow map

Everything reachable from the Profile tab, read from the code on `design/figma-profile-flow` (main at
`7fd05ff`, Profile v4 merged), 2 Nov 2026. For the Figma redesign of every page the profile leads to.
Design intent for these pages is in [../profile-v4/PAGES.md](../profile-v4/PAGES.md); this file is what the
code really does today.

Conventions:

- **push** = `Navigator.push(appRoute(...))`, the shared page route (short fade, see DESIGN_SYSTEM_EXTRACT.md).
  **sheet-route** = `appSheetRoute` (the page rises like a sheet). **edge sheet** = `showEdgeSheet` (from the bottom,
  handle, drag to close). **card** = `showCenteredSheet` / `ConfirmDialog.show` (a card centred on a scrim).
  **toast** = `PopupNotificationService.showSuccess / showError / showInfo` (position given as top / center / bottom).
- **STUB** = a main tab or another flow's boundary; not mapped further.
- Header styles: **H2** = `PageHeaderV2` (title bar of the v2 pages); **H1** = the older `PageHeader` + `GoBackButton`
  (all `SettingsScaffold` pages and the three single-field editors).

## (a) Tree

```
Profile tab  (profile/profile_page.dart, PostcardScaffold)
├─ Postcard buttons (on the photo, every state)
│  ├─ Bell ................................ push  Notifications
│  │  ├─ Friend requests card ............. push  Friend requests (Received | Sent)
│  │  │  └─ row ........................... push  Non-friend profile
│  │  ├─ row tap → NotificationRouter
│  │  │  ├─ follow / accepted ............. push  Friend profile | Non-friend profile
│  │  │  ├─ friend request ................ push  Friend requests
│  │  │  ├─ capsule / reaction / comment .. STUB  Map tab + capsule dialog
│  │  │  ├─ message ....................... STUB  opens chat with this person (or the group chat)
│  │  │  ├─ achievement ................... back to root, Profile tab (self)
│  │  │  ├─ new country ................... STUB  Camera (new capsule)  [see router]
│  │  │  └─ other ......................... nothing
│  │  ├─ row: Accept / Reject / Follow back (inline, toasts)
│  │  ├─ swipe: Read / Delete
│  │  └─ long press → selection bar → Mark read | Delete → card ConfirmDialog
│  ├─ Share ............................... push  Later card (front / back flip)
│  │  ├─ Share ............................ system share sheet (PNG of the side in view)
│  │  ├─ Copy link ........................ toast
│  │  └─ Scan a friend's code ............. push  QR scanner → push Non-friend profile
│  └─ Gear ................................ push  Settings  (see Settings subtree)
├─ Postcard itself (own)
│  ├─ cover tap ........................... card  Image options (cover): gallery | camera | delete → system picker → toast
│  ├─ stamp tap ........................... edge  Stamp sheet
│  │  ├─ Change photo ..................... card  Image options (photo) → toast
│  │  └─ Any colour ....................... edge  Any colour sheet
│  ├─ About me bubble / "Add a few words" .. push  About me editor
│  └─ pull down / scroll ................... open (294 dp) / close (200 dp) / photo strip (80 dp)
├─ My capsules card
│  ├─ capsules row ........................ STUB  My capsules (History tab)
│  ├─ + For friends ....................... STUB  Camera (capsule creation, friends)
│  └─ + For everyone ...................... STUB  Camera (capsule creation, public)
├─ Friends section
│  ├─ Add friends row (request count badge)  sheet-route  Add friends
│  │  ├─ search ........................... results list → push Non-friend profile
│  │  ├─ tile "Share your Later card" ...... push  Later card
│  │  ├─ tile "Scan a friend's code" ...... push  QR scanner → Non-friend profile
│  │  ├─ tab Requests (n) ................. received (Accept / Not now) + sent (Cancel) → row push Non-friend profile
│  │  └─ tab Suggested .................... (From contacts: flag off) + suggestions (+ Add / Requested / hide) → push Non-friend profile
│  ├─ friend stamp tap .................... card  Friend quick actions: Message | Send a capsule | View profile | Pin/Unpin
│  │  ├─ Message .......................... STUB  opens chat with this person
│  │  ├─ Send a capsule ................... STUB  Camera with recipient
│  │  ├─ View profile ..................... push  Friend profile
│  │  └─ Pin / Unpin ...................... toast
│  ├─ friend stamp long press ............. pin/unpin + toast
│  ├─ Pin slot (dashed) ................... edge  Pin friends sheet → toast
│  └─ My friends row ...................... push  My friends
│     ├─ QR icon .......................... push  QR scanner
│     ├─ Pinned row: stamp → Friend profile; Pin slot / Edit → edge Pin friends sheet
│     ├─ A–Z row .......................... push  Friend profile
│     └─ ⋯ on a row ....................... edge  Friend menu (stays on page after Remove)
├─ Places section
│  ├─ "Open map" pill ..................... STUB  Map tab
│  └─ Passport row ........................ push  Passport (WorldPage, own)
│     ├─ Share (top right) ................ system share sheet (PNG of the page)
│     ├─ town stamp ....................... edge  Passport stamp sheet
│     ├─ visa ............................. edge  Passport visa sheet
│     └─ empty page "Make a capsule" ...... STUB  Camera
└─ Achievements section (FeatureFlags.achievements)
   ├─ streak row (own) .................... push  Streak
   │  ├─ Make a capsule ................... STUB  Camera
   │  └─ reminder switch / time ........... Material time picker, toast on denied permission
   ├─ a mark .............................. edge  Achievement sheet → "See in Passport" → push Passport
   └─ All achievements · n of 13 .......... push  Achievements (all)
      ├─ streak card ...................... push  Streak
      └─ a mark ........................... edge  Achievement sheet

Friend profile  (friends/pages/your_friend_profile_page.dart, PostcardScaffold)
├─ back / share (system share of their link) / ≡ → edge Friend menu
│  ├─ Pin / Unpin to my profile ........... toast
│  ├─ Share their card .................... system share sheet (link only)
│  ├─ Follow switch ....................... toast Followed / Unfollowed
│  ├─ Remove friend ....................... card Remove confirm → leaves the page
│  ├─ Block ............................... card ConfirmDialog
│  └─ Report .............................. edge Report reason sheet → toast
├─ Open chat .............................. STUB  opens chat with this person
├─ Send a capsule ......................... STUB  Camera with recipient (private)
├─ <Name>'s capsules strip ................ opened: STUB capsule dialog; locked: STUB Map tab focused
├─ <Name>'s Passport ...................... push  Passport (opens at "You and <name>")
└─ Achievements (if they share them) ...... marks → Achievement sheet (no Passport link); All → Achievements

Non-friend profile  (friends/pages/add_friend_profile_page.dart, old layout)
├─ back / share (system share) / ⋯ → card OptionsMenu: Report | Block
├─ main button: Add | Pending (info toast) | View profile (→ Friend profile) | My profile (info toast)
└─ request received: Accept | Reject ; request sent: Cancel   (toasts)

Settings  (settings/settings_page.dart, SettingsScaffold, H1)
├─ Mini postcard "Edit profile" ........... push  Edit profile
│  ├─ (live own postcard: cover / stamp / About me taps as on the profile)
│  ├─ Name ................................ push  Name
│  ├─ Username ............................ push  Username
│  ├─ About me ............................ push  About me editor
│  ├─ Home town ........................... edge  Home town sheet → toast on failure
│  ├─ Cover photo ......................... card  Image options (cover)
│  ├─ Your photo .......................... card  Image options (photo)
│  └─ Stamp ............................... edge  Stamp sheet → Any colour
├─ Account: Name | Username | Email | Password | Sign-in methods (no tap) | Edit profile
├─ Notifications and privacy: Notifications | Privacy | Blocked users | App permissions
│  ├─ Notifications: system banner → OS settings; place alert → card "Location all the time" → OS dialogs;
│  │                 streak reminder → time picker; quiet hours → 2 time pickers
│  ├─ Blocked users: Unblock (inline)
│  └─ App permissions: switch → card "Open settings" → OS app settings
├─ This phone: Appearance | Language | Map and camera | Data and storage
│  └─ Data and storage: Clear cache → card confirm → toast; Download my data → system share sheet
├─ Support: Help | About
│  ├─ Help: 6 FAQ rows (expand); Contact support / Report a problem → mail app (toast if none); Copy info → toast
│  └─ About: Version; Privacy policy / Terms → browser (toast if fails); Map data and licenses → edge Map credits
│            sheet (→ browser links); Licenses → Flutter LicensePage
├─ Log out ................................ card ConfirmDialog → STUB auth (login page)
└─ Delete account ......................... push  Delete account → card ConfirmDialog → STUB auth (welcome)

Global overlays that lead into this flow
├─ MomentCard (achievement / streak moment, top overlay) → tap → push Achievements
└─ NewStampMoment (card, after creating a capsule in a new town) → "Open Passport" → push Passport (focus town)

Not reachable / not built
├─ Followers / Following lists ............ do not exist (P-09); the counts on the postcard are plain text
├─ Chat → profile (C-01) .................. does not exist for 1:1 chats (header avatar/name not tappable, no menu row);
│                                            only the group members sheet opens profiles
├─ CompleteProfilePage .................... only from the auth gate (missing name/username), not from Settings
└─ Dead code: profile/widgets/profile_page_header*.dart, profile_background_picture.dart, profile_picture.dart,
   profile_header_background_image.dart, friends/widgets/friend_requests_count.dart is used only by the Add friends row,
   shared/widgets/user/user_square_avatar.dart (unused)
```

## (b) Screens

States are as coded: L = loading, E = empty, Er = error, P = populated. "none" means the code has no such state.

| # | Screen | File | Opened from (how) | Opens | States (as coded) | Data shown | Main l10n keys | Shared components | Known problems |
|---|---|---|---|---|---|---|---|---|---|
| 1 | Profile (own) | `features/profile/profile_page.dart`, `postcard/own_postcard.dart`, `postcard/postcard_scaffold.dart`, `postcard/profile_postcard.dart` | Profile tab | Notifications, Later card, Settings, image options, Stamp sheet, About me, History tab, Camera, Add friends, quick actions, Pin sheet, My friends, Map tab, Passport, Streak, Achievement sheet, Achievements | Postcard: default 200 dp / pulled open 294 dp / strip 80 dp. Cover: busy (LaterLoadingBar "Updating") / unresolved (skeleton colour) / no cover (green 28 % + "Add a cover photo" chip) / photo. Stamp: photo / initial + camera badge / busy. About: dashed prompt / bubble. Friends card: L (4 skeleton stamps) / E ("no friends" subtitle) / P. Capsules card: 0 (solid pills + hint) / n. Places: 0 countries hint / counts. Achievements: streams, no L state | name, @username · home town, About me, followers · following · countries, cover, stamp (shape/colour), own capsule count / places / together, friends (pinned + recent, max 5), countries/towns, streak, 5 marks, n of 13 | `profileMyCapsules`, `profileFriendsSection`, `profilePlacesSection`, `achievementsTitle`, `profileFollowers`, `profileFollowing`, `profileCountries`, `profileAboutPrompt`, `profileAddCover`, `profileUpdating`, `profileStampLabel`, `profileCapsulesCount`, `profileNoCapsules`, `profileNoCapsulesHint`, `profileCapsulesLine`, `profileNewForFriends`, `profileNewForEveryone`, `profileAddFriends`, `profileNoFriendsAction`, `profileMyFriends`, `profileNoFriends`, `profileOpenMap`, `worldTitle`, `profileStampsHint`, `profileCountriesTowns`, `profileAllAchievements`, `achievementsCount`, `achievementsNoneYet`, `achievementsStreakDays`, `streakNoneTitle`, `streakStartToday`, `achievementsStreakTodayDone`, `achievementsStreakKeep` | PostcardScaffold, ProfilePostcard, ProfilePhotoStrip, PostcardIconButton, StampSpeechBubble, ProfileStamp, UnreadNotificationBadge (CountBadge), SectionTitleV2, CardV2, RowV2, PillV2, FriendStamp, CountBadge, AchievementsPanel, StreakFlame | P-01 open in a new form: counts are one line with ellipsis (`maxLines: 1`), never stack; Russian "подписчиков · подписок · страны" truncates. P-02 fixed (SectionTitleV2 for all four). P-03 superseded by v4, but the 🔥 emoji flame remains (G-01). P-04 CountBadge now centres with `widthFactor: 1` (likely fixed, needs phone). P-09 counts not tappable. |
| 2 | Edit profile | `profile/edit_profile_page.dart` | Settings mini postcard or "Edit profile" row (push) | Name, Username, About me (push); Home town (edge); Image options (card); Stamp sheet (edge) | P only; values show "Add" when empty | live postcard, name, @username, About me, home town, "Classic · White" | `editProfileTitle`, `editProfileHint`, `editProfileAboutYou`, `editProfileYourPostcard`, `settingsName`, `settingsUsername`, `settingsAbout`, `editProfileHomeTown`, `editProfileAdd`, `editProfileCover`, `editProfilePhoto`, `editProfileChange`, `editProfileStamp`, `editProfileStampValue` | PageHeaderV2, OwnPostcard, GroupLabelV2, CardV2Rows, RowV2 | Not reachable from the profile itself (only via Settings; PAGES.md planned a long press on the postcard, not built). Name/Username are duplicated in Settings > Account. Figma had inline fields + Save; code is rows to separate pages. Remove-cover is inside the image menu only. |
| 3 | Name | `settings/pages/name_settings_page.dart` | Settings > Name, Edit profile > Name (push) | — | busy on Save; toast success / error | name field | `settingsName`, `settingsNameDescription`, `settingsNameHint`, `settingsNameUpdated`, `commonSave` | PageHeader (H1), GoBackButton, OptionsInputField, DefaultGreenButton | H1 header next to H2 Edit profile. |
| 4 | Username | `settings/pages/username_settings_page.dart` | Settings > Username, Edit profile (push) | — | busy; toast success / error (no live "available / taken" as in Figma) | username field | `settingsUsername`, `settingsUsernameDescription`, `settingsUsernameHint`, `settingsUsernameUpdated`, `commonSave` | PageHeader (H1), OptionsInputField, DefaultGreenButton | H1; no availability state. |
| 5 | About me editor | `settings/pages/about_settings_page.dart` | postcard About bubble / prompt; Edit profile > About me (push) | — | busy; toast success / error | about text (max 100) | `settingsAbout`, `settingsAboutDescription`, `settingsAboutHint`, `settingsAboutUpdated`, `commonSave` | PageHeader (H1), DefaultGreenButton | H1; Figma counter said 150, rules allow 100. |
| 6 | Later card (share own profile) | `profile/share/share_profile_page.dart`, `share/sharing_service.dart` | postcard Share (push); Add friends tile (push) | system share sheet, QR scanner (push) | P; front / back (3D flip); sharing busy disables Share; toast on share error / link copied | front: postcard + Later logo + link; back: About me on ruled lines signed, stamp, postmark (today, town), QR, name/username/link | `laterCardTitle`, `laterCardTurn`, `laterCardTurnBack`, `laterCardSide`, `laterCardBack`, `laterCardPost`, `laterCardScanMe`, `laterCardScanFriend`, `profileShare`, `profileCopyLink`, `profileShareMessage`, `profileShareSubject`, `profileErrorShare`, `profileLinkCopied`, `profileErrorCopyLink` | PageHeaderV2, PillV2, ProfileStamp, QrImageView | P-10 (sat too high): the page was rebuilt; it is still a top-aligned list, needs the phone. Figma's in-app share sheet (friends first, Save image) not built: system sheet. S-01: owner's share icons committed 1 Nov (`5e91d78`), likely fixed. |
| 7 | QR scanner | `friends/pages/qr_code_scanner_page.dart` | Later card, Add friends tile, My friends QR icon (`AppRoutes.scanProfileQr`, push) | returns the link → Non-friend profile | camera live; invalid code → Material SnackBar; no permission-denied state | camera, overlay frame | `friendsQrTitle`, `friendsQrHint`, `friendsQrInvalid` | GoBackButton | Uses a red Material SnackBar, not the app toast. No denied-camera state. |
| 8 | Notifications | `notifications/notifications_page.dart`, `widgets/notifications_list.dart`, `notification_item.dart` | postcard bell (push) | Friend requests, profiles, chat, map, camera (NotificationRouter) | E per filter (floating icon card) / P grouped Today / Earlier; pull to refresh; selection mode; no L and no Er state (empty shows while loading) | filters All / Friends / Capsules / Places; friend requests card (stamps + count); rows with stamp / pin / logo leading, sentence, time, thumbnail, unread dot; news from Later | `notificationsTitle`, `notificationsFilterFriends`, `notificationsFilterCapsules`, `notificationsFilterPlaces`, `notificationsFriendRequests`, `notificationsEmptyAll/Friends/Capsules/Places`, `notificationsFromLater`, `notificationsSwipeRead`, `notificationsSwipeDelete`, `notificationsFollowBack`, `notificationsNowFriends`, `friendsAccept`, `friendsReject`, `friendsFollowing`, `notificationsSelectedCount`, `notificationsMarkAsRead`, `notificationsDeleteConfirm`, `notificationsMarkedRead`, `notificationsDeleted`, `notificationsUnreadBadge` | PageHeaderV2, NotificationFilterPills (PillV2), CardV2, CardV2Rows, GroupLabelV2, UserStamp, ProfileStamp, CountBadge, IdleFloat, AppStaggerScope/Item, ConfirmDialog, DefaultIconButton | P-05 reversed: filters are PillV2 pills here, Requests / Add friends use AppSegmentedTabs; the two switches differ again. No loading state. |
| 9 | Friend requests | `friends/pages/friend_requests_page.dart` | Notifications requests card; notification of a request (push) | Non-friend profile (push) | E per tab (DefaultEmptyInboxInfo) / P | received rows (Accept / Not now), sent rows (Cancel) | `friendsRequestsTitle`, `friendsRequestsReceivedTab`, `friendsRequestsSentTab`, `friendsRequestsEmptyTitle/Subtitle`, `friendsSentEmptyTitle/Subtitle`, `friendsAccept`, `friendsNotNow`, `commonCancel` | PageHeaderV2, AppSegmentedTabs, PersonRowV2, PillV2, DefaultEmptyInboxInfo | Duplicates the Requests tab of Add friends. P-05 see above. P-06 rows now 16 / 13 sp (PersonRowV2): likely fixed. |
| 10 | Friend profile | `friends/pages/your_friend_profile_page.dart`, `profile/postcard/user_postcard.dart` | quick action View profile, My friends rows, pinned row, notifications, Non-friend profile "View profile", capsule author row, group members (push) | Friend menu (edge), system share, Chat STUB, Camera STUB, capsule dialog / Map STUB, Passport (push), Achievement sheet, Achievements | postcard states as own (no edit); capsules strip L (skeleton cards) / E / P; achievements only if `showAchievements` | their cover, stamp, name (verified), @username · town, About me, followers · following · countries, their capsules shared with you, countries/towns, achievements | `friendsOpenChat`, `friendsSendCapsule`, `profileFriendCapsules`, `friendsFriendCapsulesTitle`, `friendsFriendCapsulesEmpty`, `profilePlacesSection`, `profileFriendPassport`, `profileCountriesTowns`, `achievementsTitle`, `friendsShareProfile`, `commonBack` | PostcardScaffold, UserPostcard, UserStamp, VerifiedName, PostcardIconButton, CardV2Rows, RowV2, SectionTitleV2, AppPressable, AppNetworkImage, AchievementsPanel | Capsule strip swallows errors (`catchError` → empty). Figma "2 you both have" subtitle not shown (only countries · towns). Share sends a link only (no their card). |
| 11 | Non-friend profile ("add friend") | `friends/pages/add_friend_profile_page.dart`, `widgets/profile/*` | search / suggestions / requests rows, QR scan, deep link, notifications, capsule author (push) | Friend profile (push), Report / Block, system share | relation: self / none / requestSent / requestReceived / friends; busy spinner on the button; info toasts | cover (32 % of height), round avatar r=100, name + counts, About line | `friendsAdd`, `friendsPending`, `friendsViewProfile`, `friendsMyProfile`, `friendsAccept`, `friendsReject`, `commonCancel`, `friendsThisIsYou`, `friendsRequestPendingInfo`, `friendsRequestReceivedInfo`, `friendsReport`, `friendsBlock`, `profileFollowers`, `profileFollowing`, `profileVerified` | AddFriendProfileHeader (UserRoundedBackgroundImage, ShadowTopOverlay, ProfileActionButtonsRow: DefaultIconButton ×3), AddFriendProfileAvatar (UserRoundAvatar), UserNameAndUsername, UserAboutLine, OptionsMenu | Not converted to Profile v4: round avatar, not their stamp, old header and buttons (breaks the "always a stamp" rule of PAGES.md). 45 % bottom padding. |
| 12 | Add friends | `friends/pages/add_friends_page.dart`, `widgets/add_friends/*`, `widgets/requests/*` | Profile Add friends row; Messages tab empty / new chat (sheet-route, rises) | Later card, QR scanner, Non-friend profile (push), From contacts sheet (flag off) | search: L (UserRowSkeleton ×n) / Er (note + retry) / E / P; tabs Requests (n) / Suggested; Requests E | search results, tiles (Later card preview, scan), requests received + sent, suggestions with reason | `friendsAddTitle`, `friendsSearchPeopleHint`, `friendsSearchResults`, `friendsShareCardTile`, `friendsScanTile`, `friendsRequestsTab`, `friendsSuggestedTab`, `friendsPeopleYouMayKnow`, `friendsAskedToBeFriend`, `friendsSentByYou`, `friendsRequestsEmptyTitle`, `friendsNoRequestsHint`, `friendsNoSuggestions`, `friendsFindByUsernameHint`, `friendsAddPlus`, `friendsRequested`, `friendsAccept`, `friendsNotNow` | PageHeaderV2, DefaultSearchBar, CardV2, AppPressable, AppSegmentedTabs, PersonRowV2, PillV2, UserStamp, UserRowSkeleton | P-08 still open: `AppRoutes.toAddFriends` uses `appSheetRoute` (rises) while every other page fades. P-07 lists now share PersonRowV2: likely fixed. |
| 13 | My friends | `friends/pages/my_friends_page.dart`, `widgets/my_friends/*` | Profile "My friends" row (push) | QR scanner, Friend profile (push), Pin sheet (edge), Friend menu (edge) | L = blank `Center()` (no skeleton); E (`friendsEmpty`) / no matches; P (A–Z with letter headers, pinned row on top, count footer) | pinned (max 3), all friends A–Z with stamps | `friendsMyFriendsTitle`, `friendsSearchHint`, `friendsQrTitle`, `friendsPinnedOnProfile`, `friendsEdit`, `profilePin`, `friendsMoreFor`, `friendsCount`, `friendsEmpty`, `friendsNoMatches` | PageHeaderV2, DefaultSearchBar, DefaultIconButton, DefaultEmptyInboxInfo, PersonRowV2, MoreDotsButton, AppPressable | Loading is an empty screen. Pin limit 3 (Figma 5). |
| 14 | Achievements (all) | `achievements/achievements_view.dart` (`AchievementsPage`) | Profile "All achievements" row; MomentCard tap (push) | Streak (push), Achievement sheet (edge) | P only (stream; progress computed before it arrives) | streak card, 13 marks in 4 groups (Capsules, Places, Friends, Habits), n of 13 | `achievementsTitle`, `achievementsDescription`, `achievementsGroupCapsules/Places/Friends/Habits`, `achievementsCount`, `achievementsStreakDays` | PageHeaderV2, CardV2, AchievementMark, StreakFlame | 🔥 emoji (G-01). |
| 15 | Streak | `streak/streak_page.dart`, `streak_calendar.dart`, `streak_reminder_controls.dart` | Profile streak row (own only), Achievements streak card (push) | Camera STUB; time picker | P only (today done / not; at-risk hours left) | flame + count, hours left, this week (done, today dashed), month grid, best streak, reminder switch + time | `streakPageTitle`, `streakDaysCount`, `streakKeepHoursLeft`, `streakSafe`, `streakStartToday`, `streakThisWeek`, `streakBest`, `streakRemindAt`, `streakReminderPushOff`, `streakMakeCapsule`, `streakReminderTimeTitle`, `streakReminderDenied` | PageHeaderV2, CardV2, AppSwitch, DefaultGreenButton (old green button on a v2 page), StreakFlame | Emoji flame. Reminder Android only (switch hidden elsewhere). |
| 16 | Passport (own / friend) | `world/world_page.dart`, `passport/*` | Profile Passport row; friend Places row (opens at You and <name>); Achievement sheet "See in Passport"; NewStampMoment (push) | stamp / visa sheets (edge), system share, Camera STUB | L = blank (`SizedBox.shrink` until the stream emits); no Er; booklet leaves: cover, together (friend), photo page, stamps or empty page, visas, your year | countries, towns, capsules per town, first entry, stamps, visas (2-letter codes), year summary, compare with friend | `worldTitle`, `profileFriendPassport`, `passportShare`, `passportShareText`, `passportCoverOwn/Friend`, `passportTapToOpen`, `passportSwipeHint`, `passportStampsHint`, `passportVisasHint`, `passportEmptyTitle/Body/Friend`, `passportMakeCapsule`, `passportName`, `passportSurname`, `passportGivenNames`, `passportHomeTown`, `passportFirstEntry`, `passportVisa`, `passportYearLabel`, `passportNewThisYear`, `passportTogetherLabel`, `passportBothLabel`, `passportOnlyYou`, `passportOnlyThem`, `passportNothingShared` | PageHeaderV2, PillV2, UserStamp, PassportPaper | Loading is blank. Share is the system sheet (Figma: in-app share a page). |
| 17 | Settings | `settings/settings_page.dart`, `widgets/settings_scaffold.dart` | postcard gear (push) | all sub pages below, Edit profile, Log out card | P; values "Loading…" while profile is null | mini postcard, name, @username, email, password set / Google, sign-in methods, notifications on/off, default visibility, blocked count, theme, language, map look | `settingsTitle`, `editProfileTitle`, `settingsSectionAccount`, `settingsSectionNotificationsPrivacy`, `settingsSectionThisPhone`, `settingsSectionSupport`, `settingsName`, `settingsUsername`, `settingsEmail`, `settingsPassword`, `settingsSignedInWithGoogle`, `settingsSignInMethods`, `settingsSignInEmail`, `settingsNotifications(On/Off)`, `settingsPrivacy`, `settingsBlockedUsers`, `settingsBlockedNobody`, `settingsBlockedCount`, `settingsAppPermissions`, `settingsAppearance`, `settingsLanguage`, `settingsMapAndCamera`, `settingsDataAndStorage`, `settingsHelp`, `settingsAbout`, `settingsLogOut`, `settingsLogOutConfirm`, `settingsDeleteAccount`, `commonLoading` | SettingsScaffold (H1), MiniOwnPostcard, OptionsSection, OptionsSettingsRow, DefaultText, ConfirmDialog | Whole settings tree uses the old H1 header and backgroundAlt, unlike the v2 pages it sits among. "Google" hard-coded. Edit profile appears twice (postcard + row). Places alerts / streak reminder are inside Notifications, not a row of their own as in Figma. |
| 18 | Email | `settings/pages/email_settings_page.dart` | Settings (push) | — | password account: new email + password → "link sent" note; Google account: note only; toast (center) on error | current email | `settingsEmail`, `settingsEmailDescription`, `settingsEmailNewHint`, `settingsYourPassword`, `settingsPasswordConfirmsNote`, `settingsEmailSendLink`, `settingsEmailLinkSent`, `settingsEmailGoogleDescription`, `settingsEmailGoogleNote` | SettingsScaffold, OptionsInputField, SettingsNote | |
| 19 | Password | `settings/pages/password_settings_page.dart` | Settings (push) | — | password: current / new / repeat + Forgot; Google: note; toasts | — | `settingsPassword`, `settingsPasswordDescription`, `settingsPasswordCurrent`, `settingsPasswordNew`, `settingsPasswordRepeat`, `settingsPasswordForgot`, `settingsPasswordChanged`, `settingsPasswordResetSent`, `settingsPasswordResetFailed`, `settingsPasswordGoogleDescription`, `settingsPasswordGoogleNote`, `commonSave` | SettingsScaffold, OptionsInputField, OptionsSection, OptionsSettingsRow | |
| 20 | Notification settings | `settings/pages/notification_settings_page.dart` | Settings (push) | OS settings, location card, OS permission dialogs, time pickers | system-blocked banner (if denied); push off greys the rest; places section only if supported; streak section only if Android + flags | push on/off; notify about: messages, followers, friend requests, capsules; Places: nearby, new country (this phone); Streak: reminder + time; More activity: reactions, comments, achievements, news; How: preview, sound, vibrate; Quiet hours from / until | `settingsNotifications*` (Allow, Push, PushOff, Messages, Followers, FriendRequests, Capsules, Reactions, Comments, Achievements, News, Preview, Sound, Vibrate, Streak, MuteHint, OffInPhone, BlockedFooter), `settingsSectionNotifyAbout/Places/Streak/MoreActivity/How/QuietHours`, `settingsPlacesNearby/Country(+Hint)/Footer/AlwaysTitle/Message/Continue/Denied`, `settingsStreakReminderHint/Time`, `settingsStreakFooter`, `settingsQuietHours(From/Until)`, `settingsQuietFrom/Until` | SettingsScaffold, OptionsSection, OptionsSwitchRow, OptionsSettingsRow, ConfirmDialog | Long page (8 sections). |
| 21 | Privacy | `settings/pages/privacy_settings_page.dart` | Settings (push) | — | P; toast on save failure | new capsules: Public / Friends / Private + approximate location; visibility: find by name, find by contacts (flag), read receipts, show achievements | `settingsPrivacy`, `settingsPrivacyDescription`, `settingsSectionNewCapsules`, `settingsVisibilityPublic/Friends/Private(+Hint)`, `settingsPrivacyApproximate(+Hint)`, `settingsPrivacyNewCapsulesFooter`, `settingsSectionVisibility`, `settingsPrivacyFindByName/Contacts(+Hint)`, `settingsPrivacyReadReceipts(+Hint)`, `settingsPrivacyAchievements(+Hint)`, `settingsErrorSaveFailed` | SettingsScaffold, OptionsSection, SettingsChoiceRow, OptionsSwitchRow | |
| 22 | Blocked users | `settings/pages/blocked_users_page.dart` | Settings (push) | — | E (DefaultEmptyInboxInfo) / row L (UserRowSkeleton) / P; Unblock → "Unblocking…" | blocked people, deleted account fallback | `settingsBlockedUsers`, `settingsBlockedDescription`, `settingsBlockedEmpty`, `settingsBlockedEmptyHint`, `settingsUnblock`, `settingsUnblocking`, `settingsDeletedAccount` | SettingsScaffold, UserListTile (UserRoundAvatar), DefaultTextButton, UserRowSkeleton, DefaultEmptyInboxInfo | Round avatars, not stamps. Unblock has no confirm and no success toast. |
| 23 | App permissions | `settings/pages/permissions_settings_page.dart` | Settings (push) | card → OS app settings | L (Material CircularProgressIndicator) / P | camera, location, notifications with status text | `settingsAppPermissions`, `settingsPermissionsDescription`, `settingsPermissionCamera/Location(+Description)`, `settingsPermissionNotificationsDescription`, `settingsPermissionGranted/Denied/Restricted/Limited/PermanentlyDenied/Provisional`, `settingsPermissionRevokeTitle/Body`, `settingsPermissionRequiredTitle/Body`, `settingsPermissionOpenSettings` | PageHeader (H1, own scaffold), GoBackButton, AppSwitch, ConfirmDialog | Material spinner instead of LaterLoadingBar; own scaffold, not SettingsScaffold. |
| 24 | Appearance | `settings/pages/appearance_settings_page.dart` (`AppearanceSettingsPage`) | Settings (push) | — | P | theme System / Light / Dark; size Small / Standard / Large | `settingsAppearance`, `settingsAppearanceDescription`, `settingsSectionTheme`, `settingsThemeSystem/Light/Dark`, `settingsSectionSize`, `settingsSizeSmall/Standard/Large`, `settingsSizeFooter` | SettingsScaffold, OptionsSection, SettingsChoiceRow | |
| 25 | Language | same file (`LanguageSettingsPage`) | Settings (push) | — | P | System + en, de, es, pl, ru (each in its own name) | `settingsLanguage`, `settingsLanguageDescription`, `settingsLanguageSystem`, `settingsLanguageSystemHint`, `settingsLanguageFooter` | SettingsScaffold, OptionsSection, SettingsChoiceRow | Russian falls back to a system font (G-02). |
| 26 | Map and camera | `settings/pages/device_settings_page.dart` | Settings (push) | — | P | map look (hidden on MapLibre), start camera back / front, photo quality, save to gallery, uploads on Wi-Fi only, km / miles | `settingsMapAndCamera`, `settingsDeviceDescription`, `settingsSectionMap/Camera/Photos/Distances`, `settingsMapLook*`, `settingsCameraBack/Front`, `settingsPhotoQuality*`, `settingsSaveToGallery(+Hint)`, `settingsUploadsWifiOnly(+Hint)`, `settingsUnitsKilometres/Miles`, `settingsCameraFooter` | SettingsScaffold, OptionsSection, SettingsChoiceRow, OptionsSwitchRow | |
| 27 | Data and storage | `settings/pages/storage_settings_page.dart`, `settings/data_export.dart` | Settings (push) | card confirm, system share (export) | cache size "Loading…" → size; clearing; toasts | cache size | `settingsDataAndStorage`, `settingsStorageDescription`, `settingsStorageCache`, `settingsStorageClearCache`, `settingsStorageClear`, `settingsStorageClearConfirm`, `settingsStorageClearing`, `settingsStorageCleared`, `settingsStorageFooter`, `settingsDownloadData(+Hint)` | SettingsScaffold, OptionsSection, OptionsSettingsRow, ConfirmDialog | |
| 28 | Help | `settings/pages/help_page.dart` | Settings (push) | mail app, clipboard | P; FAQ rows expand in place | 6 FAQ, contact rows | `settingsHelp`, `settingsHelpDescription`, `settingsSectionQuestions`, `settingsFaq{Capsule,Visibility,Friends,Notifications,Block,Delete}{Question,Answer}`, `settingsSectionContact`, `settingsHelpContactSupport`, `settingsHelpReportProblem`, `settingsHelpCopyInfo`, `settingsHelpContactFooter`, `settingsHelpCopied`, `settingsHelpNoEmailApp`, `settingsHelpSubjectQuestion/Problem` | SettingsScaffold, OptionsSection, OptionsSettingsRow | |
| 29 | About (the app) | `settings/pages/about_page.dart` | Settings (push) | browser, Map credits sheet (edge), Licenses (push) | version "..." until loaded; toast if a link fails | version, privacy, terms, map data, licenses | `settingsAbout`, `settingsAboutVersion`, `settingsAboutPrivacy`, `settingsAboutTerms`, `settingsAboutMapData`, `settingsAboutLicenses`, `settingsAboutOpenFailed`, `appName` | SettingsScaffold, OptionsSection, OptionsSettingsRow | Same label `settingsAbout` as the About me row in Edit profile (two different "About" pages). |
| 30 | Licenses | Flutter `showLicensePage` | About > Licenses | per-package pages | Flutter's own | packages, Later logo 64, version | `appName` | Material LicensePage | Unstyled Material page (only themed by ThemeData). |
| 31 | Delete account | `settings/pages/delete_account_page.dart` | Settings (push) | card confirm → auth STUB | busy; toast (center) on error; cancelled re-auth silent | — | `settingsDeleteAccount`, `settingsDeleteDescription`, `settingsDeleteNote`, `settingsYourPassword`, `settingsGoogleConfirmsNote`, `settingsDeleteButton`, `settingsDeleteConfirm`, `commonDelete` | SettingsScaffold (destructive red button), SettingsNote, OptionsInputField, ConfirmDialog | |
| — | Followers / Following | — | — | — | — | — | — | — | P-09: not built. `UserNameAndUsername(showCounts)` and the postcard show the numbers only. |
| — | Complete profile | `settings/pages/complete_profile_page.dart` | auth gate only | — | busy; toast | name + username | `settingsCompleteProfileTitle/Description/NoProfile`, `settingsLogOut`, `commonContinue` | PageHeader, OptionsInputField | Not part of this flow; listed because it lives in settings/pages. |

## Stub boundaries

| Stub | Reached from | Code |
|---|---|---|
| Map tab | Places "Open map"; a locked capsule in a friend's strip (focused); capsule notifications | `selectedPageNotifier.value = AppTabs.map` (+ `MapFocus`) |
| My capsules (History tab) | Capsules card row | `selectedPageNotifier.value = AppTabs.history` |
| Chat with this person | friend quick action Message; friend profile Open chat; message notification | `AppRoutes.toChat` |
| Group chat | group message notification | `AppRoutes.toGroupChat` |
| Capsule creation (camera, then Create) | + For friends / + For everyone; Send a capsule (with recipient, private); Streak "Make a capsule"; Passport empty page; NotificationRouter new-capsule | `AppRoutes.toCamera` (sheet-route) |
| Capsule detail dialog | an opened capsule in a friend's strip; capsule notifications (over the map) | `CapsuleDetailDialog.show` |
| Auth (login / welcome) | Log out; Delete account | `SessionController.signOut`, `AppRoutes.backToRoot` |
| System | share sheet (Later card, friend link, Passport page, data export); OS app settings; mail app; browser; image picker / camera; time picker; license page | — |

## Sheets, menus, dialogs, overlays

| # | What | Kind | Trigger | Text keys |
|---|---|---|---|---|
| 1 | Image options: cover | card (`ImageOptionsSheet`, OptionsMenu) | own cover tap; Edit profile > Cover photo | `profileBackgroundTitle`, `profileImageFromGallery`, `profileImageTakePhoto`, `profileBackgroundDelete` |
| 2 | Image options: photo | card | Stamp sheet > Change photo; Edit profile > Your photo | `profilePictureTitle`, `profileImageFromGallery`, `profileImageTakePhoto`, `profilePictureDelete` |
| 3 | Stamp sheet | edge | own stamp tap; Edit profile > Stamp | `stampTitle`, `stampSubtitle`, `stampChangePhoto`, `stampShapeClassic/Rounded/Round/Soft/Ticket/Polaroid`, `stampColour`, `stampColourWhite/Paper/Green/Yellow/Orange/Red/Blue/Forest/Black`, `stampColourAny`, `stampDone` |
| 4 | Any colour | edge (over the stamp sheet) | Stamp sheet > Any | `stampColourAny`, `stampPreview`, `stampColourHex`, `stampColourRecent`, `stampDone` |
| 5 | Home town | edge (keyboard) | Edit profile > Home town | `editProfileHomeTown`, `editProfileHomeTownNote`, `commonSave` |
| 6 | Friend quick actions | card (OptionsMenu with title) | tap a friend stamp on the profile | name, `profileQuickMessage`, `profileQuickCapsule`, `profileViewProfile`, `profilePin` / `profileUnpin` |
| 7 | Pin friends | edge | Pin slot on profile; My friends pinned row Edit / Pin slot | `friendsPinSheetTitle`, `friendsPinSheetCount`, `friendsPinSheetSearch`, `friendsDone` |
| 8 | Friend menu (`FriendOptionsModal`) | edge | ≡ on friend profile; ⋯ on My friends rows | their name/username, `friendsPinToProfile` / `friendsUnpinFromProfile`, `friendsShareTheirCard`, `friendsFollowRow` (switch), `friendsRemoveFriend`, `friendsBlock`, `friendsReport` |
| 9 | Remove friend confirm | card (custom) | Friend menu > Remove friend | `friendsRemoveConfirm`, `friendsRemoveAction`, `friendsRemoving`, `commonCancel` |
| 10 | Block confirm | card (ConfirmDialog) | Friend menu / non-friend menu / chat menu > Block | `friendsBlockConfirm`, `friendsBlock` |
| 11 | Report reason | edge (`ReportReasonSheet`) | Friend menu / non-friend menu > Report | `capsulesReportTitle`, `capsulesReportSpam/Abuse/Nudity/Violence/Privacy/Other` |
| 12 | Non-friend options | card (OptionsMenu, both red) | ⋯ on Non-friend profile | `friendsReport`, `friendsBlock` |
| 13 | From contacts | edge (flag `contactSuggestions` = false) | Add friends > Suggested | `friendsFromContacts`, `friendsFromContactsExplain`, `friendsFromContactsGo`, `friendsFromContactsNone/TooSoon/Denied/Failed` |
| 14 | Achievement | edge | a mark (profile, Achievements, friend's) | `achievementsTier`, `achievementsProgressOf`, `achievementsDone`, `achievementsAllLevels`, `achievementsSeePassport` (own only) |
| 15 | Passport stamp | edge | a town stamp in the Passport | `passportStampFirstHere`, `passportStampFirstIn`, `worldCapsules` |
| 16 | Passport visa | edge | a visa | `passportVisa`, `passportFirstEntry`, `profileTowns`, `worldCapsules` |
| 17 | Streak reminder time | Material time picker | Streak page / Notification settings time row | `streakReminderTimeTitle` |
| 18 | Quiet hours from / until | Material time picker | Notification settings | `settingsQuietFrom`, `settingsQuietUntil` |
| 19 | Location all the time | card (ConfirmDialog, green) | turning on a place alert | `settingsPlacesAlwaysTitle`, `settingsPlacesAlwaysMessage`, `settingsPlacesAlwaysContinue`, `commonCancel` |
| 20 | Permission revoke / required | card (ConfirmDialog) | App permissions switch | `settingsPermissionRevokeTitle/Body` or `settingsPermissionRequiredTitle/Body`, `settingsPermissionOpenSettings` |
| 21 | Clear cache | card (ConfirmDialog) | Data and storage > Clear | `settingsStorageClearConfirm` |
| 22 | Map credits | edge | About > Map data and licenses (also the map's ⓘ) | `mapCreditsTitle`, `mapCreditsDescription`, `mapCreditsImprove`, `mapCreditsRenderer` |
| 23 | Log out | card (ConfirmDialog) | Settings > Log out | `settingsLogOutConfirm` |
| 24 | Delete account | card (ConfirmDialog) | Delete account > button | `settingsDeleteConfirm`, `commonDelete` |
| 25 | Delete notifications | card (ConfirmDialog) | selection bar > Delete | `notificationsDeleteConfirm`, `commonDelete`, `commonCancel` |
| 26 | Notification selection bar | bottom bar | long press a notification | `notificationsSelectedCount`, `notificationsMarkAsRead`, `commonDelete`, `commonCancel` |
| 27 | MomentCard | overlay toast (drops from top, queued) | an achievement level or a streak day reached | `momentsAchievementLabel`, `momentsAchievementMore`, `momentsStreakLabel`, `momentsStreakBody`, `achievementsTier`, `achievementsStreakDays` |
| 28 | NewStampMoment | card | first capsule in a new town (from capsule creation) | `stampsNew`, `stampsTownNumber`, `stampsPageLabel`, `stampsOpenPassport`, `stampsLater` |
| 29 | StreakCard | card | the streak pill on the Map (outside this flow) | `achievementsStreakDays`, `streakAtRisk`, `streakSafe`, `streakLongest`, `streakMakeCapsule` |
| 30 | QR invalid | Material SnackBar (red) | scanning a non-profile code | `friendsQrInvalid` |

### Toasts (PopupNotificationService)

| Where | Kind · position | Keys |
|---|---|---|
| Cover / photo change | success / error · top | `profileBackgroundUpdated`, `profilePictureUpdated`, failure message |
| Stamp save, home town save | error · top | `stampSaveFailed`, `editProfileHomeTownFailed` |
| Name / Username / About me | success / error · (page default) | `settingsNameUpdated`, `settingsUsernameUpdated`, `settingsAboutUpdated` |
| Pin / unpin | success / error | `profilePinned`, `profileUnpinned`, `profilePinnedUpdated`, `profilePinLimit` |
| Later card, share link | error / success | `profileErrorShare`, `profileLinkCopied`, `profileErrorCopyLink` |
| Friend actions | success / info / error · bottom (center on the non-friend profile) | `friendsRequestSent`, `friendsRequestAccepted`, `friendsRequestCancelled`, `friendsRequestRejected`, `friendsRequestAlreadyExists`, `friendsSuggestionRemoved` |
| Non-friend main button | info · center | `friendsThisIsYou`, `friendsRequestPendingInfo`, `friendsRequestReceivedInfo` |
| Friend menu follow switch | success / error | `friendsFollowed`, `friendsUnfollowed` |
| Report | success / error | `capsulesReportSent`, `messagesReportFailed` |
| Block / unblock / remove | error only · bottom | failure message |
| Notifications | info / error · bottom | `notificationsMarkedRead`, `notificationsDeleted` |
| Settings pages | various | `settingsErrorSaveFailed`, `settingsPlacesAlwaysDenied`, `streakReminderDenied`, `settingsStorageCleared`, `settingsHelpCopied`, `settingsHelpNoEmailApp`, `settingsAboutOpenFailed`, `settingsPasswordChanged`, `settingsPasswordResetSent`, `settingsPasswordResetFailed` |
| Passport share | error · bottom | `profileErrorShare` |

## Backlog items in this area: state in today's code

| ID | Item | Today |
|---|---|---|
| P-01 | Followers / following wrap badly in Russian | Open, changed: `PostcardCounts` is one line with ellipsis; long Russian plurals are cut, never stacked. |
| P-02 | Section labels in the "My capsules" style | Fixed: all four sections use `SectionTitleV2`. |
| P-03 | Profile in the original Later style, no emoji | Superseded by Profile v4 (postcard); the 🔥 emoji flame remains in the Achievements panel, Streak page, MomentCard. |
| P-04 | Count badges off-centre | Likely fixed: `CountBadge` centres with `Center(widthFactor: 1)`; check on the phone. |
| P-05 | Friend-request tabs identical to the notifications switch | Open again: Requests and Add friends use `AppSegmentedTabs`, Notifications now uses PillV2 filter pills. |
| P-06 | Names in friend requests too small | Likely fixed: `PersonRowV2` 16 sp name, 13 sp username. |
| P-07 | Add friends list looks different | Likely fixed: every friends list uses `PersonRowV2`. |
| P-08 | Add friends opens with a different animation | Open: `appSheetRoute` (rises) in `AppRoutes.toAddFriends`. |
| P-09 | Followers / following lists | Open: not built; counts not tappable. |
| P-10 | Share profile page too high | Page rebuilt as the Later card; still a top-aligned list under the header; needs the phone. |
| C-01 | Tap name / avatar in a chat to open the profile | Open: chat header avatar and title have no tap; 1:1 chat menu has no View profile; only group member sheets open profiles. |
| S-01 | Original share icon back | Likely fixed: the owner's share icons were committed on 1 Nov (`5e91d78`); confirm with the owner. |
| G-01 | No emoji in the UI | Open: `streak_flame.dart` draws 🔥 as text (profile, streak, moments, map pill); reactions ❤️😂… in `capsule.dart`; 📷 🎤 in `chat.dart`; '✕' on the camera (stickers are intended). |
| G-02 | Cyrillic font close to Inria Sans | Open: the registered InriaSans files (400, 700, italic) have no Cyrillic glyphs (U+0400–04FF), so Russian falls back to the system font; see DESIGN_SYSTEM_EXTRACT.md. |

## Other problems seen (not in the backlog)

1. The non-friend profile was never moved to Profile v4: round 200 dp avatar, old header, old buttons.
2. Two header systems: H2 (`PageHeaderV2`) on v2 pages, H1 (`PageHeader` + `GoBackButton`, `backgroundAlt`) on all of Settings and the Name / Username / About me editors reached from Edit profile.
3. Loading states missing or blank: My friends (`Center()`), Passport (`SizedBox.shrink`), Notifications (shows empty); friend capsule strip hides errors as empty.
4. Round avatars where PAGES.md says "always a stamp": Blocked users (`UserListTile`), the non-friend profile, chat header.
5. Toast positions vary for the same kind of message (top for profile pictures, center on the non-friend profile and Delete account, bottom elsewhere); QR scanner uses a Material SnackBar.
6. Material widgets left unstyled: CircularProgressIndicator (App permissions, friend menu follow switch, add-friend button), time pickers, LicensePage.
7. Edit profile is only reachable through Settings; Name / Username live in two places.
8. Dead code that could confuse the redesign: `profile_page_header.dart`, `profile_page_header_action_buttons.dart`, `profile_background_picture.dart`, `profile_picture.dart`, `profile_header_background_image.dart`, `user_square_avatar.dart`.
9. Not built from PAGES.md: in-app share sheet, "Friends since", per-person mute, friends who have an achievement, username availability check, 150-char counter (100 kept), pin limit 5 (3 kept).
10. Friend requests exist twice (Notifications card → Friend requests page, and the Requests tab of Add friends), each with its own tab control.
