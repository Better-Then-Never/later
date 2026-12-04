import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_routes.dart';
import '../../core/assets/app_assets.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../shared/motion/app_motion_widgets.dart';
import '../../shared/widgets/popup/popup_notification_service.dart';
import 'auth_controller.dart';
import 'auth_scope.dart';
import 'widgets/auth_art.dart';
import 'widgets/auth_ui.dart';
import 'widgets/legal_notice.dart';

/// The first thing a new user sees (Figma "Sign in / Welcome"): three
/// pages that say what Later is, each a picture and two lines, and under
/// them, always there, the ways in: create an account, Google, log in.
/// Nothing has to be read or swiped through first.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => const AuthScope(child: _Welcome());
}

class _Welcome extends StatefulWidget {
  const _Welcome();

  @override
  State<_Welcome> createState() => _WelcomeState();
}

class _WelcomeState extends State<_Welcome> {
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _google() async {
    final result = await context.read<AuthController>().signInWithGoogle();
    if (!mounted) return;
    if (result.failure case final failure?) {
      PopupNotificationService.showError(
        context: context,
        message: failure.message,
      );
    }
  }

  /// How far page [index] is from the middle of the screen, in pages.
  double _drift(int index) {
    if (!_pages.hasClients || !_pages.position.haveDimensions) {
      return index.toDouble();
    }
    return index - (_pages.page ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final busy = context.select<AuthController, bool>((c) => c.busy);
    final slides = [
      _Slide(
        tint: AppColors.brandGreen,
        strength: 0.2,
        title: l10n.authIntroLeaveTitle,
        text: l10n.authIntroLeaveText,
        art: (drift) =>
            LeaveArt(caption: l10n.authIntroLeaveCaption, drift: drift),
      ),
      _Slide(
        tint: AppColors.infoBlue,
        strength: 0.14,
        title: l10n.authIntroOpenTitle,
        text: l10n.authIntroOpenText,
        art: (drift) => OpenArt(
          caption: l10n.authIntroOpenCaption,
          friend: l10n.authIntroOpenFriend,
          initial: 'B',
          drift: drift,
        ),
      ),
      _Slide(
        tint: AppColors.passportPaper,
        strength: 1,
        title: l10n.authIntroPassportTitle,
        text: l10n.authIntroPassportText,
        art: (drift) => PassportArt(drift: drift),
      ),
    ];
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AuthStyle.maxWidth),
            child: AppStaggerScope(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: AppStaggerItem(
                      index: 0,
                      child: PageView.builder(
                        controller: _pages,
                        itemCount: slides.length,
                        itemBuilder: (context, index) => AnimatedBuilder(
                          animation: _pages,
                          builder: (context, _) => _SlideView(
                            slide: slides[index],
                            drift: _drift(index),
                          ),
                        ),
                      ),
                    ),
                  ),
                  AppStaggerItem(
                    index: 2,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AuthStyle.textSide,
                        20,
                        AuthStyle.textSide,
                        0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: AnimatedBuilder(
                              animation: _pages,
                              builder: (context, _) => AuthDots(
                                count: slides.length,
                                page: -_drift(0),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          AuthButton(
                            label: l10n.authCreateAccount,
                            onPressed: busy
                                ? null
                                : () => AppRoutes.toCreateAccount(context),
                          ),
                          const SizedBox(height: 10),
                          AuthButton(
                            kind: AuthButtonKind.white,
                            icon: AppIcons.authGoogle,
                            label: l10n.authContinueWithGoogle,
                            busy: busy,
                            onPressed: _google,
                          ),
                          const SizedBox(height: 8),
                          AuthLinkLine(
                            text: l10n.authHaveAccount,
                            link: l10n.authGoToLogIn,
                            onTap: () => AppRoutes.toLogin(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const LegalNotice(),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Slide {
  const _Slide({
    required this.tint,
    required this.strength,
    required this.title,
    required this.text,
    required this.art,
  });

  final Color tint;
  final double strength;
  final String title;
  final String text;
  final Widget Function(double drift) art;
}

/// One page: the picture in its tinted panel, as tall as there is room,
/// the title (two lines, shrunk to the width if a language runs long) and
/// the words under it, centred like the buttons (owner, 4 Dec).
class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.drift});

  final _Slide slide;
  final double drift;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: 12),
      const Spacer(),
      AuthHero(
        tint: slide.tint,
        strength: slide.strength,
        child: slide.art(drift),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AuthStyle.textSide,
          20,
          AuthStyle.textSide,
          0,
        ),
        child: Semantics(
          header: true,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              slide.title,
              textAlign: TextAlign.center,
              style: AuthStyle.title(context),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(
          AuthStyle.textSide,
          10,
          AuthStyle.textSide,
          0,
        ),
        // Two lines are kept for it, so the pages are the same height.
        child: SizedBox(
          height: 40,
          child: Text(
            slide.text,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AuthStyle.subtitle(context),
          ),
        ),
      ),
      const Spacer(),
    ],
  );
}
