import 'dart:async';

import 'package:flutter/services.dart';

import '../../core/logging/app_logger.dart';

/// Parses and queues incoming links (Android intent channel, QR codes) and
/// runs them once the signed-in home screen is ready, instead of guessing
/// with fixed delays. Links are to profiles or to capsules.
class AppLinkHandler {
  AppLinkHandler({required this.onOpenProfile, this.onOpenCapsule});

  /// Opens the profile of [userId], an account id or a username;
  /// provided by the router.
  final void Function(String userId) onOpenProfile;

  /// Opens capsule [capsuleId] (if the user may see it); provided by the
  /// router.
  final void Function(String capsuleId)? onOpenCapsule;

  static const _channel = MethodChannel('later.app/deeplink');
  static const _webHost = 'later-da778.web.app';

  /// The link waiting for the home screen: a profile or a capsule.
  ({String? userId, String? capsuleId})? _pending;
  bool _homeReady = false;

  void init() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'handleDeepLink' && call.arguments is String) {
        handleLink(call.arguments as String);
      }
    });
    unawaited(_fetchInitialLink());
  }

  Future<void> _fetchInitialLink() async {
    try {
      final link = await _channel.invokeMethod<String>('getInitialLink');
      if (link != null) handleLink(link);
    } on PlatformException catch (e) {
      AppLogger.warning('Could not read the initial link', error: e);
    } on MissingPluginException {
      // Platforms without the channel (tests, iOS without the handler).
    }
  }

  /// Whether [uri] is one of the app's own web addresses.
  static bool _ours(Uri uri) => uri.scheme == 'https' && uri.host == _webHost;

  /// The second part of `/<kind>/<what>` on the app's web address.
  static String? _webPath(Uri uri, String kind) {
    final parts = uri.pathSegments.where((p) => p.isNotEmpty).toList();
    return _ours(uri) && parts.length == 2 && parts.first == kind
        ? parts.last
        : null;
  }

  /// Whose profile [link] is: an account id or a username (see
  /// [isUsername]). Accepts `later://profile/<uid>`,
  /// `https://later-da778.web.app/u/<username or uid>` and the address from
  /// before 13 Dec 2026, `https://later-da778.web.app/?userId=<uid>`.
  static String? profileUserId(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null) return null;
    String? id;
    if (uri.scheme == 'later' && uri.host == 'profile') {
      id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    } else if (_ours(uri)) {
      id = _webPath(uri, 'u') ?? uri.queryParameters['userId'];
    }
    // Only what an account id or a username can be: never a path into the
    // database.
    return id != null && _userRef.hasMatch(id) ? id : null;
  }

  static final _userRef = RegExp(r'^[A-Za-z0-9._-]{1,128}$');
  static final _username = RegExp(r'^[a-z0-9._-]{3,30}$');

  /// Whether [ref] from a profile link may be a username (firestore.rules,
  /// validUsername): then it is looked up before it is taken for an id.
  static bool isUsername(String ref) => _username.hasMatch(ref);

  static bool isProfileLink(String link) => profileUserId(link) != null;

  /// The link to share for a profile: `/u/<username>`, or `/u/<uid>` where
  /// the link must outlive a change of username (a printed QR code).
  static String profileWebLink(String userId, {String? username}) {
    final name = username?.trim().toLowerCase() ?? '';
    return 'https://$_webHost/u/${isUsername(name) ? name : userId}';
  }

  /// Accepts `later://capsule/<id>`, `https://later-da778.web.app/c/<id>`
  /// and the address from before 13 Dec 2026,
  /// `https://later-da778.web.app/?capsuleId=<id>`.
  static String? capsuleId(String link) {
    final uri = Uri.tryParse(link.trim());
    if (uri == null) return null;
    String? id;
    if (uri.scheme == 'later' && uri.host == 'capsule') {
      id = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    } else if (_ours(uri)) {
      id = _webPath(uri, 'c') ?? uri.queryParameters['capsuleId'];
    }
    return id == null || !RegExp(r'^[A-Za-z0-9_-]{1,64}$').hasMatch(id)
        ? null
        : id;
  }

  /// The link to share for capsule [id]: a page with its card that opens
  /// the app.
  static String capsuleWebLink(String id) => 'https://$_webHost/c/$id';

  void handleLink(String link) {
    final capsule = capsuleId(link);
    final user = capsule == null ? profileUserId(link) : null;
    if (capsule == null && user == null) return;
    _pending = (userId: user, capsuleId: capsule);
    _flush();
  }

  void onHomeReady() {
    _homeReady = true;
    _flush();
  }

  void onHomeGone() => _homeReady = false;

  void _flush() {
    final link = _pending;
    if (!_homeReady || link == null) return;
    _pending = null;
    if (link.capsuleId case final id?) {
      onOpenCapsule?.call(id);
    } else if (link.userId case final id?) {
      onOpenProfile(id);
    }
  }
}
