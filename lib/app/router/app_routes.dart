import 'package:flutter/material.dart';

import '../../features/capsules/opening/capsule_locks.dart';
import '../../data/models/capsule.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/create_account_page.dart';
import '../../features/auth/reset_password_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/friends/pages/qr_code_scanner_page.dart';
import '../../features/settings/settings_page.dart';
import '../../features/profile/share/share_profile_page.dart';
import '../../features/friends/pages/add_friend_profile_page.dart';
import '../../features/friends/pages/add_friends_page.dart';
import '../../features/friends/pages/followers_page.dart';
import '../../features/friends/pages/friend_requests_page.dart';
import '../../features/friends/pages/my_friends_page.dart';
import '../../features/friends/pages/your_friend_profile_page.dart';
import '../../features/capsules/camera/camera_arrival.dart';
import '../../features/capsules/camera/camera_page.dart';
import '../../features/capsules/creation/capsule_creation_page.dart';
import '../../features/capsules/creation/creation_draft.dart';
import '../../features/messages/chat_page.dart';
import '../../features/capsules/social/capsule_detail_dialog.dart';
import '../../features/map/map_focus.dart';
import '../../core/l10n/l10n.dart';
import '../../core/logging/app_logger.dart';
import '../../data/models/friend_request.dart';
import '../../data/repositories/repositories.dart';
import '../../features/friends/friends_store.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import '../shell/selected_page.dart';
import 'package:provider/provider.dart';
import 'app_link_handler.dart';
import 'app_page_route.dart';
import '../../core/theme/app_colors.dart';

/// Every navigation in the app goes through here. All pages use the same
/// short fade (AppMotion.fast); "Add friends" slides up like a sheet.
abstract final class AppRoutes {
  static final navigatorKey = GlobalKey<NavigatorState>();

  static NavigatorState? get _nav => navigatorKey.currentState;

  /// Pops everything above the root (the auth gate).
  static void backToRoot() => _nav?.popUntil((route) => route.isFirst);

  // Auth
  /// [replace]: in place of the page it is opened from (log in and create
  /// account swap, so Back always leads to the welcome page).
  static Future<void> toLogin(BuildContext context, {bool replace = false}) =>
      _auth(context, const LoginPage(), replace);

  static Future<void> toCreateAccount(
    BuildContext context, {
    bool replace = false,
  }) => _auth(context, const CreateAccountPage(), replace);

  static Future<void> toResetPassword(
    BuildContext context, {
    String email = '',
  }) => Navigator.of(context).push(appRoute(ResetPasswordPage(email: email)));

  static Future<void> _auth(BuildContext context, Widget page, bool replace) {
    final nav = Navigator.of(context);
    final route = appRoute<void>(page);
    return replace ? nav.pushReplacement(route) : nav.push(route);
  }

  // Capsules
  /// Camera for a new capsule; with [recipientId] the capsule is sent to
  /// that friend. [guideUrl] is an older photo of the same place, shown
  /// faintly over the picture so the new one lines up with it.
  static Future<void> toCamera(
    BuildContext context, {
    CapsulePrivacy? privacy,
    String? recipientId,
    String? guideUrl,
    bool replace = false,
    Rect? from,
  }) {
    final page = CameraPage(
      initialPrivacy: privacy,
      recipientId: recipientId,
      guideUrl: guideUrl,
    );
    // From the navigation bar's button the camera grows out of it and the
    // button becomes the shutter; from anywhere else it rises like a sheet.
    final route = from == null
        // On solid black: the camera's own ground lets a little through,
        // and the page it rises over showed in it (owner, 13 Dec).
        ? appSheetRoute<void>(
            ColoredBox(color: AppColors.mediaBlack, child: page),
          )
        : CameraOpenRoute<void>(builder: (_) => page, origin: from);
    final nav = Navigator.of(context);
    return replace ? nav.pushReplacement(route) : nav.push(route);
  }

  /// The camera for Retake on the Create page: gives back the new photo
  /// (or loop) instead of opening a new capsule.
  static Future<CameraShot?> retakePhoto(BuildContext context) => Navigator.of(
    context,
  ).push(appSheetRoute<CameraShot>(const CameraPage(retake: true)));

  /// Capsule form after taking the photo (replaces the camera route).
  static Future<void> toCapsuleCreation(
    BuildContext context, {
    required String imagePath,
    List<String> framePaths = const [],
    CapsulePrivacy? privacy,
    String? recipientId,
    bool replace = false,
    CreationDraft? draft,
  }) {
    final route = appRoute<void>(
      CapsuleCreationPage(
        imagePath: imagePath,
        framePaths: framePaths,
        initialPrivacy: privacy,
        recipientId: recipientId,
        draft: draft,
      ),
    );
    final nav = Navigator.of(context);
    return replace ? nav.pushReplacement(route) : nav.push(route);
  }

  // Profile area
  static Future<void> toSettings(BuildContext context) =>
      Navigator.of(context).push(appRoute(const SettingsPage()));

  static Future<void> toNotifications(BuildContext context) =>
      Navigator.of(context).push(appRoute(const NotificationsPage()));

  static Future<void> toShareProfile(BuildContext context) =>
      Navigator.of(context).push(appRoute(const ShareProfilePage()));

  // Friends
  static Future<void> toAddFriends(BuildContext context, {String query = ''}) =>
      // A page like every other, pushed from the right (P-08).
      Navigator.of(context).push(appRoute(AddFriendsPage(query: query)));

  static Future<void> toFriendRequests(BuildContext context) =>
      Navigator.of(context).push(appRoute(const FriendRequestsPage()));

  static Future<void> toMyFriends(BuildContext context) =>
      Navigator.of(context).push(appRoute(const MyFriendsPage()));

  /// Who follows [uid] and whom they follow; [following] opens that tab.
  static Future<void> toFollowers(
    BuildContext context,
    String uid, {
    bool following = false,
  }) => Navigator.of(
    context,
  ).push(appRoute(FollowersPage(uid: uid, following: following)));

  static Future<void> toAddFriendProfile(BuildContext context, String userId) =>
      Navigator.of(
        context,
      ).push(appRoute(AddFriendProfilePage(userId: userId)));

  static Future<void> toFriendProfile(BuildContext context, String friendUid) =>
      Navigator.of(
        context,
      ).push(appRoute(YourFriendProfilePage(friendUid: friendUid)));

  /// Someone's profile: the friend's page when they are a friend, the
  /// add-friend page otherwise (a chat's header, a group's members).
  static Future<void> toProfile(BuildContext context, String uid) =>
      context.read<FriendsStore>().relationTo(uid) == FriendRelation.friends
      ? toFriendProfile(context, uid)
      : toAddFriendProfile(context, uid);

  // Messages
  static Future<void> toChat(BuildContext context, String friendUid) =>
      Navigator.of(context).push(appRoute(ChatPage(friendUid: friendUid)));

  static Future<void> toGroupChat(BuildContext context, String groupId) =>
      Navigator.of(context).push(appRoute(ChatPage.group(groupId: groupId)));

  static Future<String?> toQrScanner(BuildContext context) =>
      Navigator.of(context).push<String>(appRoute(const QRScannerPage()));

  /// Scans a QR code and opens the profile it links to (other codes are
  /// ignored, as before).
  static Future<void> scanProfileQr(BuildContext context) async {
    final result = await toQrScanner(context);
    if (result == null || !AppLinkHandler.isProfileLink(result)) return;
    final ref = AppLinkHandler.profileUserId(result);
    if (ref == null || !context.mounted) return;
    final userId = await profileIdOf(context, ref);
    if (context.mounted) await toAddFriendProfile(context, userId);
  }

  /// The account behind [ref] from a profile link: a username is looked
  /// up; anything else, or a name nobody has, is taken for the id itself.
  static Future<String> profileIdOf(BuildContext context, String ref) async {
    if (!AppLinkHandler.isUsername(ref)) return ref;
    try {
      return await context.read<UserRepository>().uidOfUsername(ref) ?? ref;
    } catch (e) {
      AppLogger.warning('Looking up a linked username failed', error: e);
      return ref;
    }
  }

  /// Capsule link from outside: the capsule over the map (its place in
  /// view when it has one), or a note when the user may not see it.
  static Future<void> openCapsuleFromLink(String capsuleId) async {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    final l10n = context.l10n;
    Capsule? capsule;
    try {
      capsule = await context.read<CapsuleRepository>().getById(capsuleId);
    } catch (e) {
      AppLogger.warning('Could not open the linked capsule', error: e);
    }
    final root = navigatorKey.currentContext;
    if (root == null || !root.mounted) return;
    if (capsule == null) {
      PopupNotificationService.showError(
        context: root,
        message: l10n.capsulesLinkNotShared,
      );
      return;
    }
    backToRoot();
    selectedPageNotifier.value = AppTabs.map;
    if (capsule.location != null) root.read<MapFocus>().focus(capsule);
    // Opened here (a place capsule waits on the map for its spot).
    if (CapsuleLocks.openAt(root, capsule, DateTime.now())) {
      await CapsuleDetailDialog.show(root, capsule);
    }
  }

  /// Profile link from outside (deep link, QR): opens the add-friend profile
  /// on top of the current screen.
  static Future<void> openProfileFromLink(String ref) async {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    final userId = await profileIdOf(context, ref);
    if (context.mounted) await toAddFriendProfile(context, userId);
  }
}
