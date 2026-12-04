import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../shared/widgets/popup/popup_notification_service.dart';
import '../mail_app.dart';
import 'auth_art.dart';
import 'auth_ui.dart';

/// Counts the seconds until an email may be sent again (a minute after
/// each one), so a link is never asked for over and over.
class ResendClock extends ChangeNotifier {
  ResendClock({this.wait = const Duration(seconds: 60)}) {
    restart();
  }

  final Duration wait;
  Timer? _tick;
  int _left = 0;

  /// Seconds still to wait; 0 when another email may go out.
  int get left => _left;
  bool get ready => _left == 0;

  /// "0:42".
  String get label =>
      '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}';

  void restart() {
    _tick?.cancel();
    _left = wait.inSeconds;
    _tick = Timer.periodic(const Duration(seconds: 1), (timer) {
      _left--;
      if (_left <= 0) {
        _left = 0;
        timer.cancel();
      }
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }
}

/// "An email is on its way" (Figma "Confirm email / Sent" and "Reset
/// password / Sent"): the envelope in a tinted panel, a title, a line,
/// "Open my email" and what else the page offers under it.
class MailSentView extends StatelessWidget {
  const MailSentView({
    super.key,
    required this.tint,
    required this.strength,
    required this.title,
    required this.text,
    required this.actions,
    this.top = const AuthTopRow(),
  });

  final Color tint;
  final double strength;
  final String title;
  final String text;

  /// Under "Open my email".
  final List<Widget> actions;
  final Widget top;

  static Future<void> _openMail(BuildContext context) async {
    if (await MailApp.open() || !context.mounted) return;
    PopupNotificationService.showError(
      context: context,
      message: context.l10n.authMailOpenFailed,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AuthStyle.maxWidth),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      top,
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AuthStyle.cardSide,
                        ),
                        child: AspectRatio(
                          aspectRatio: 379 / 300,
                          child: AuthPanel(
                            tint: tint,
                            strength: strength,
                            child: const EnvelopeArt(),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AuthStyle.textSide,
                          24,
                          AuthStyle.textSide,
                          0,
                        ),
                        child: Semantics(
                          header: true,
                          child: Text(title, style: AuthStyle.title(context)),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AuthStyle.textSide,
                          9,
                          AuthStyle.textSide,
                          30,
                        ),
                        child: Text(text, style: AuthStyle.subtitle(context)),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AuthStyle.textSide,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuthButton(
                              label: l10n.authOpenMail,
                              onPressed: () => _openMail(context),
                            ),
                            const SizedBox(height: 10),
                            ...actions,
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
