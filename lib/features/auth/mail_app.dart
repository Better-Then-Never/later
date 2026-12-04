import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/logging/app_logger.dart';

/// Opens the phone's email app at its inbox, to find the link Later just
/// sent (not a new message to write).
abstract final class MailApp {
  /// False when no email app could be opened.
  static Future<bool> open() async {
    try {
      if (Platform.isAndroid) {
        await const AndroidIntent(
          action: 'android.intent.action.MAIN',
          category: 'android.intent.category.APP_EMAIL',
          flags: [Flag.FLAG_ACTIVITY_NEW_TASK],
        ).launch();
        return true;
      }
      // Apple Mail's inbox.
      return await launchUrl(
        Uri.parse('message://'),
        mode: LaunchMode.externalApplication,
      );
    } catch (e) {
      AppLogger.warning('Could not open the email app', error: e);
      return false;
    }
  }
}
