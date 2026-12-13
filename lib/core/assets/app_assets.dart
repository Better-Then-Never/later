/// Typed access to every bundled asset. UI code must not use raw asset paths;
/// `test/core/app_assets_test.dart` checks that each path exists and that
/// every bundled file is referenced here.
/// Folders of the hand-drawn icons and of their dark-theme variants
/// (`tool/make_dark_icons.dart`, served by `ThemedAssetBundle`).
abstract final class AppAssetDirs {
  static const icons = 'assets/icons/';
  static const iconsDark = 'assets/icons_dark/';

  /// Optional artwork per achievement, named by its id with .png (see
  /// docs/ux/ACHIEVEMENTS.md).
  static const achievements = 'assets/achievements/';
}

abstract final class AppImages {
  static const laterLogo = 'assets/images/later_logo.png';

  static const all = [laterLogo];
}

/// The MapLibre map's styles (tool/map/make_map_style.js,
/// docs/map/DECISION.md).
abstract final class AppMapStyles {
  static const light = 'assets/map/style_light.json';
  static const dark = 'assets/map/style_dark.json';

  static const all = [light, dark];
}

abstract final class AppAnimations {
  static const laterLogoLoading = 'assets/animations/later_logo_loading.gif';

  /// The loader's first frame, still (pull to refresh before letting go).
  static const laterLogoStill = 'assets/animations/later_logo_still.png';

  static const all = [laterLogoLoading, laterLogoStill];
}

abstract final class AppIcons {
  // The owner's drawings that took the place of Material icons (13 Dec):
  // black, shown through DrawnIcon, which colours them.
  static const drawnReactionLaugh = 'assets/drawn/reaction_laugh.png';
  static const drawnReactionWow = 'assets/drawn/reaction_wow.png';
  static const drawnReactionSad = 'assets/drawn/reaction_sad.png';
  static const drawnReactionFire = 'assets/drawn/reaction_fire.png';
  static const drawnReactionClap = 'assets/drawn/reaction_clap.png';
  static const drawnMore = 'assets/drawn/more.png';
  static const drawnLockedCapsule = 'assets/drawn/locked_capsule.png';
  static const drawnViewFull = 'assets/drawn/view_full.png';
  static const drawnDelete = 'assets/drawn/delete.png';
  static const drawnBlock = 'assets/drawn/block.png';
  static const drawnReport = 'assets/drawn/report.png';
  static const drawnEdit = 'assets/drawn/edit.png';
  static const drawnInfo = 'assets/drawn/info.png';
  static const drawnVerified = 'assets/drawn/verified.png';
  static const drawnToastDone = 'assets/drawn/toast_done.png';
  static const drawnToastError = 'assets/drawn/toast_error.png';
  static const drawnToastInfo = 'assets/drawn/toast_info.png';
  static const drawnPhotoPlaceholder = 'assets/drawn/photo_placeholder.png';
  static const drawnFlame = 'assets/drawn/flame.png';
  static const drawnBadgeCamera = 'assets/drawn/badge_camera.png';
  static const drawnBadgeCollection = 'assets/drawn/badge_collection.png';
  static const drawnBadgeWorld = 'assets/drawn/badge_world.png';
  static const drawnBadgeLayers = 'assets/drawn/badge_layers.png';
  static const drawnBadgeCompass = 'assets/drawn/badge_compass.png';
  static const drawnBadgePlane = 'assets/drawn/badge_plane.png';
  static const drawnBadgeHeart = 'assets/drawn/badge_heart.png';
  static const drawnBadgeChat = 'assets/drawn/badge_chat.png';
  static const drawnBadgeGroup = 'assets/drawn/badge_group.png';
  static const drawnBadgeNight = 'assets/drawn/badge_night.png';
  static const drawnBadgeSunrise = 'assets/drawn/badge_sunrise.png';
  static const drawnBadgeEye = 'assets/drawn/badge_eye.png';
  static const drawnFlashOn = 'assets/drawn/flash_on.png';
  static const drawnFlashOff = 'assets/drawn/flash_off.png';

  /// The drawings in colour (20 Dec): shown as drawn, not coloured in code;
  /// the whole 512 px square, where the black ones are its middle 400.
  static const drawnInColour = {
    drawnReactionLaugh,
    drawnReactionWow,
    drawnReactionSad,
    drawnReactionFire,
    drawnReactionClap,
    drawnFlame,
    drawnBadgeCamera,
    drawnBadgeCollection,
    drawnBadgeWorld,
    drawnBadgeLayers,
    drawnBadgeCompass,
    drawnBadgePlane,
    drawnBadgeHeart,
    drawnBadgeChat,
    drawnBadgeGroup,
    drawnBadgeNight,
    drawnBadgeSunrise,
    drawnBadgeEye,
  };

  // Auth
  static const authGoogle = 'assets/icons/auth/google.png';
  static const authFacebook = 'assets/icons/auth/facebook.png';
  static const authPasswordHidden = 'assets/icons/auth/password_hidden.png';
  static const authPasswordShown = 'assets/icons/auth/password_shown.png';

  // Camera
  static const cameraShutter = 'assets/icons/camera/shutter.png';
  static const cameraSwitch = 'assets/icons/camera/switch_camera.png';
  static const cameraFull = 'assets/icons/camera/camera_full.png';
  static const cameraFlashOff = 'assets/icons/camera/flash_off.png';
  static const cameraFlashOn = 'assets/icons/camera/flash_on.png';
  static const cameraBack = 'assets/icons/camera/back_white.png';

  // Capsule creation and history
  static const capsuleClose = 'assets/icons/capsule/close.png';
  static const capsuleLocation = 'assets/icons/capsule/location.png';
  static const capsuleMicrophone = 'assets/icons/capsule/microphone.png';
  static const capsulePinColor = 'assets/icons/capsule/pin_color.png';
  static const capsulePrivacy = 'assets/icons/capsule/privacy.png';
  static const capsuleTimer = 'assets/icons/capsule/timer.png';
  static const capsuleSendArrow = 'assets/icons/capsule/send_arrow.png';
  static const capsuleFavorites = 'assets/icons/capsule/favorites.png';
  static const _capsulePinColors = {
    'red',
    'blue',
    'green',
    'yellow',
    'orange',
    'purple',
  };

  /// Push-pin icon for a capsule colour name ("red", "blue", ...). Unknown
  /// colours fall back to red, the default capsule colour.
  static String capsulePin(String colorName) {
    final name = colorName.toLowerCase();
    return 'assets/icons/capsule/pin_${_capsulePinColors.contains(name) ? name : 'red'}.png';
  }

  /// The push pins of the friends pinned on a profile, one colour each in
  /// this order (owner, 3 Dec): the capsule pins and a pink one.
  static const pinnedFriendPins = [
    'assets/icons/capsule/pin_red.png',
    'assets/icons/capsule/pin_yellow.png',
    'assets/icons/capsule/pin_blue.png',
    'assets/icons/capsule/pin_green.png',
    'assets/icons/capsule/pin_orange.png',
    'assets/icons/capsule/pin_pink.png',
    'assets/icons/capsule/pin_purple.png',
  ];

  // Friends
  static const friendsDeleteReset = 'assets/icons/friends/delete_reset.png';
  static const friendsBook = 'assets/icons/friends/friend_book.png';
  static const friendsRequest = 'assets/icons/friends/friend_request.png';
  static const friendsRequestPage =
      'assets/icons/friends/friend_request_page.png';
  static const friendsLookFor = 'assets/icons/friends/look_for.png';
  static const friendsPending = 'assets/icons/friends/pending.png';
  static const friendsQrScan = 'assets/icons/friends/qr_scan.png';

  // History
  static const historyFilter = 'assets/icons/history/filter.png';
  static const historySort = 'assets/icons/history/sort.png';

  // Map
  static const mapPinUser = 'assets/icons/map/pin_user.png';

  /// Map marker for a capsule colour name. Unknown colours fall back to red.
  static String mapPin(String colorName) {
    final name = colorName.toLowerCase();
    return 'assets/icons/map/pin_${_capsulePinColors.contains(name) ? name : 'red'}.png';
  }

  /// The pin as it stands on the map: without its stars (they come when it
  /// is tapped, MapPinFx), every colour on the same canvas.
  static String mapPinPlain(String colorName) {
    final name = colorName.toLowerCase();
    return 'assets/icons/map/parts/plain_${_capsulePinColors.contains(name) ? name : 'red'}.png';
  }

  /// One star in the pin's colour.
  static String mapPinStar(String colorName) {
    final name = colorName.toLowerCase();
    return 'assets/icons/map/parts/star_${_capsulePinColors.contains(name) ? name : 'red'}.png';
  }

  // Messages
  static const messagesNew = 'assets/icons/messages/new_message.png';
  static const messagesChatMenu = 'assets/icons/messages/chat_menu.png';
  static const messagesSend = 'assets/icons/messages/send.png';

  // Navbar
  static const navbarAdd = 'assets/icons/navbar/add.png';
  static const navbarHistory = 'assets/icons/navbar/history.png';
  static const navbarMap = 'assets/icons/navbar/map.png';
  static const navbarMessages = 'assets/icons/navbar/messages.png';
  static const navbarProfile = 'assets/icons/navbar/profile.png';

  // Profile and shared chrome
  static const profileAddFriend = 'assets/icons/profile/add_friend.png';
  static const profileBackgroundPlaceholder =
      'assets/icons/profile/background_placeholder.png';
  static const profileChooseBackground =
      'assets/icons/profile/choose_background.png';
  static const profileChoosePhoto = 'assets/icons/profile/choose_photo.png';
  static const profileFriendSearch = 'assets/icons/profile/friend_search.png';
  static const profileMyCapsules = 'assets/icons/profile/my_capsules.png';
  static const profileMyFriends = 'assets/icons/profile/my_friends.png';
  static const profileMyFriendsBlack =
      'assets/icons/profile/my_friends_black.png';
  static const profileNoPhoto = 'assets/icons/profile/no_photo.png';
  static const goBack = 'assets/icons/profile/go_back.png';
  static const goBackCircle = 'assets/icons/profile/go_back_circle.png';
  static const goBackWhite = 'assets/icons/profile/go_back_white.png';
  static const goHere = 'assets/icons/profile/go_here.png';
  static const notifications = 'assets/icons/profile/notifications.png';
  static const notificationsBlack =
      'assets/icons/profile/notifications_black.png';
  static const notificationsBlackFull =
      'assets/icons/profile/notifications_black_full.png';
  static const openMenu = 'assets/icons/profile/open_menu.png';
  static const reply = 'assets/icons/profile/reply.png';
  static const profileDone = 'assets/icons/profile/done.png';
  static const profileWriteNewMessage =
      'assets/icons/profile/write_new_message.png';
  static const sendCapsule = 'assets/icons/profile/send_capsule.png';
  static const sendMessage = 'assets/icons/profile/send_message.png';
  static const settings = 'assets/icons/profile/settings.png';
  static const share = 'assets/icons/profile/share.png';
  static const shareBlack = 'assets/icons/profile/share_black.png';

  /// The share sign in white, on dark discs over photos in both themes.
  static const shareWhite = '${AppAssetDirs.iconsDark}profile/share_black.png';

  /// Every file under assets/icons (used by the asset test).
  static List<String> get all => [
    authGoogle,
    authFacebook,
    authPasswordHidden,
    authPasswordShown,
    cameraShutter,
    cameraSwitch,
    cameraFull,
    cameraFlashOff,
    cameraFlashOn,
    cameraBack,
    capsuleClose,
    capsuleLocation,
    capsuleMicrophone,
    capsulePinColor,
    capsulePrivacy,
    capsuleTimer,
    capsuleSendArrow,
    capsuleFavorites,
    for (final c in _capsulePinColors) capsulePin(c),
    ...pinnedFriendPins,
    friendsDeleteReset,
    friendsBook,
    friendsRequest,
    friendsRequestPage,
    friendsLookFor,
    friendsPending,
    friendsQrScan,
    historyFilter,
    historySort,
    mapPinUser,
    for (final c in _capsulePinColors) mapPin(c),
    messagesNew,
    messagesChatMenu,
    messagesSend,
    navbarAdd,
    navbarHistory,
    navbarMap,
    navbarMessages,
    navbarProfile,
    profileAddFriend,
    profileBackgroundPlaceholder,
    profileChooseBackground,
    profileChoosePhoto,
    profileFriendSearch,
    profileMyCapsules,
    profileMyFriends,
    profileMyFriendsBlack,
    profileNoPhoto,
    goBack,
    goBackCircle,
    goBackWhite,
    goHere,
    notifications,
    notificationsBlack,
    notificationsBlackFull,
    openMenu,
    reply,
    profileDone,
    profileWriteNewMessage,
    sendCapsule,
    sendMessage,
    settings,
    share,
    shareBlack,
  ];
}

/// The bundled fonts' licenses (SIL Open Font License), as (name, file).
abstract final class AppFontLicenses {
  static const all = [
    ('PT Sans', 'assets/fonts/pt_sans/OFL.txt'),
    ('Inria Serif', 'assets/fonts/inria_serif/OFL.txt'),
    ('Courier Prime', 'assets/fonts/courier_prime/OFL.txt'),
    ('Space Mono', 'assets/fonts/space_mono/OFL.txt'),
    ('Caveat', 'assets/fonts/caveat/OFL.txt'),
  ];
}

/// Sounds (played with audioplayers, whose paths start under assets/).
abstract final class AppSounds {
  /// A rubber stamp pressed on paper (tool/make_stamp_sound.py).
  static const stampThud = 'sounds/stamp_thud.wav';
}
