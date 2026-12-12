import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/logging/app_logger.dart';
import '../../data/models/geo_position.dart';

/// Directions to a place capsule ("Go there", B4).
abstract final class Directions {
  /// The place for any maps app (`geo:`): on Android the phone asks which
  /// app opens it, or uses the one the person set for maps (a tester,
  /// 8 Dec: it went straight to Google Maps, no choice of app).
  @visibleForTesting
  static Uri place(GeoPosition to, {String? label}) {
    final at = '${to.latitude},${to.longitude}';
    final name = label?.replaceAll(RegExp(r'[()]'), ' ').trim() ?? '';
    final q = Uri.encodeComponent(name.isEmpty ? at : '$at($name)');
    return Uri.parse('geo:$at?q=$q');
  }

  /// Walking directions in the iPhone's own Maps (owner, 12 Dec: the
  /// phone's maps, not Google's).
  @visibleForTesting
  static Uri appleWalk(GeoPosition to) => Uri.https('maps.apple.com', '/', {
    'daddr': '${to.latitude},${to.longitude}',
    'dirflg': 'w',
  });

  /// Walking directions on Google Maps: the app, else the browser.
  @visibleForTesting
  static Uri walk(GeoPosition to) => Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': '${to.latitude},${to.longitude}',
    'travelmode': 'walking',
  });

  /// Shows [to] in the phone's maps app: the person's choice of one on
  /// Android, Maps with a walking route on an iPhone; Google Maps' walking
  /// directions elsewhere or when neither opens. False when nothing could open.
  static Future<bool> open(GeoPosition to, {String? label}) async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        if (await launchUrl(
          place(to, label: label),
          mode: LaunchMode.externalApplication,
        )) {
          return true;
        }
      } catch (e) {
        AppLogger.warning('No maps app took the place', error: e);
      }
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        if (await launchUrl(
          appleWalk(to),
          mode: LaunchMode.externalApplication,
        )) {
          return true;
        }
      } catch (e) {
        AppLogger.warning('Maps did not open', error: e);
      }
    }
    try {
      return await launchUrl(walk(to), mode: LaunchMode.externalApplication);
    } catch (e) {
      AppLogger.warning('Could not open directions', error: e);
      return false;
    }
  }
}
