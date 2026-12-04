import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/session/session_controller.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/capsule.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/country_names.dart';
import '../../shared/widgets/app_sheets.dart';
import '../../shared/widgets/pill_v2.dart';
import '../passport/passport_data.dart';
import '../passport/passport_paper.dart';
import '../passport/passport_stamp.dart';
import '../world/world_page.dart';
import 'stamps.dart';

/// The moment a capsule lands in a new town (capsule v3 E1, in the
/// Passport's light paper, docs/passport/SPEC.md): a passport page with
/// the town's stamp in its country's outline and ink, "New stamp",
/// "Gdańsk, your 22nd town", and Open passport (where the stamp is then
/// pressed onto its page) or Later. The stamp drops from 1.4× and lands
/// with a small wobble (280 ms), its ink darkening as it settles, with one
/// medium haptic.
class NewStampMoment extends StatefulWidget {
  const NewStampMoment({
    super.key,
    required this.town,
    required this.number,
    required this.color,
    required this.countryCode,
    required this.day,
  });

  final String town;

  /// The town's number among the user's towns (22: "your 22nd town").
  final int number;
  final CapsuleColor color;
  final String? countryCode;
  final DateTime day;

  static Future<void> show(
    BuildContext context, {
    required String town,
    required int number,
    required CapsuleColor color,
    String? countryCode,
  }) => showCenteredSheet<void>(
    context,
    NewStampMoment(
      town: town,
      number: number,
      color: color,
      countryCode: countryCode,
      day: DateTime.now(),
    ),
  );

  /// Stamps on a passport page (Figma: seven on page 2); page 1 is the
  /// photo page.
  static const stampsPerPage = 7;

  @override
  State<NewStampMoment> createState() => _NewStampMomentState();
}

class _NewStampMomentState extends State<NewStampMoment>
    with SingleTickerProviderStateMixin {
  late final AnimationController _land = AnimationController(
    vsync: this,
    duration: AppMotion.stampLand,
  );
  String? _country;

  /// How the town's country stamps in the user's Passport.
  PassportStampStyle _style = PassportStampStyle.at(0);

  @override
  void initState() {
    super.initState();
    unawaited(_findStyle());
    // Lands once the page is up.
    Future<void>.delayed(AppMotion.emphasized, () {
      if (!mounted) return;
      if (AppMotion.reduced(context)) {
        _land.value = 1;
      } else {
        unawaited(
          _land.forward().whenComplete(() => HapticFeedback.mediumImpact()),
        );
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final code = widget.countryCode;
    if (code == null || _country != null) return;
    final language = context.l10n.localeName;
    unawaited(
      CountryNames().of([code], language).then((names) {
        if (mounted) setState(() => _country = names[code] ?? code);
      }),
    );
  }

  /// The country's outline and ink: its place among the countries of the
  /// user's Passport (a new country takes the next).
  Future<void> _findStyle() async {
    final code = widget.countryCode;
    if (code == null) return;
    try {
      final uid = context.read<SessionController>().uid;
      if (uid == null) return;
      final world = await context
          .read<SocialRepository>()
          .watchWorld(uid)
          .first
          .timeout(const Duration(seconds: 2));
      if (mounted) {
        setState(() => _style = PassportData.styleOf(world, code));
      }
    } catch (_) {
      // Offline, or no Passport at hand: the first style.
    }
  }

  @override
  void dispose() {
    _land.dispose();
    super.dispose();
  }

  void _openPassport() {
    final uid = context.read<SessionController>().uid;
    Navigator.of(context).pop();
    if (uid == null) return;
    final root = Navigator.of(context, rootNavigator: true);
    unawaited(root.push(WorldPage.route(uid: uid, focusTown: widget.town)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final page = 2 + (widget.number - 1) ~/ NewStampMoment.stampsPerPage;
    return Material(
      type: MaterialType.transparency,
      child: Container(
        width: 280,
        height: 330,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.passportPaperLight,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: AppColors.passportShadow,
              offset: Offset(0, 6),
              blurRadius: 18,
            ),
          ],
        ),
        child: Stack(
          children: [
            // The security print along the page's edges.
            const Positioned(
              left: 18,
              right: 18,
              top: 7.2,
              height: 9.6,
              child: CustomPaint(painter: PassportMicroLines()),
            ),
            const Positioned(
              left: 18,
              right: 18,
              bottom: 7.2,
              height: 9.6,
              child: CustomPaint(painter: PassportMicroLines()),
            ),
            // The spine's shade.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 16,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.mediaBlack.withValues(alpha: 0.14),
                      AppColors.mediaBlack.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 26,
              top: 24,
              child: Text(l10n.stampsPageLabel, style: PassportStyles.label),
            ),
            Positioned(
              right: 18,
              top: 22,
              child: ExcludeSemantics(
                child: CustomPaint(
                  size: PassportPerforation.sizeOf(page),
                  painter: PassportPerforation(page),
                ),
              ),
            ),
            Positioned(
              left: 38.22,
              top: 52,
              width: 186.9,
              height: 150,
              child: AnimatedBuilder(
                animation: _land,
                builder: (context, child) {
                  final t = _land.value;
                  // From 1.4× to a touch under, then settling (the wobble).
                  final scale = t < 0.7
                      ? 1.4 - 0.44 * Curves.easeIn.transform(t / 0.7)
                      : 0.96 +
                            0.04 *
                                Curves.easeOut.transform(
                                  ((t - 0.7) / 0.3).clamp(0.0, 1.0),
                                );
                  final wobble = math.sin(t * math.pi * 2) * (1 - t) * 0.05;
                  return Opacity(
                    // Hidden until it drops; the ink darkens as it lands.
                    opacity: t == 0 ? 0 : 0.6 + 0.4 * t,
                    child: Transform.rotate(
                      angle: 8 * math.pi / 180 + wobble,
                      child: Transform.scale(scale: scale, child: child),
                    ),
                  );
                },
                child: Center(
                  child: Semantics(
                    container: true,
                    image: true,
                    label: [widget.town, ?_country].join('. '),
                    child: PassportStamp(
                      style: _style,
                      town: widget.town,
                      date: PassportData.day(widget.day, l10n.localeName),
                      count: l10n.passportNewStamp,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 214,
              child: Column(
                children: [
                  Text(
                    l10n.stampsNew,
                    style: AppTextStyles.sectionTitle.copyWith(
                      height: 1.2,
                      color: AppColors.passportPrint,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.stampsTownNumber(
                      widget.town,
                      Stamps.ordinal(widget.number, l10n.localeName),
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: kAppFontFamily,
                      fontSize: 13,
                      height: 1.25,
                      color: AppColors.passportInk,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Long words or a large text size: smaller, never cut.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PillV2(
                            label: l10n.stampsOpenPassport,
                            size: PillV2Size.small,
                            onTap: _openPassport,
                          ),
                          const SizedBox(width: 10),
                          PillV2(
                            label: l10n.stampsLater,
                            kind: PillV2Kind.outline,
                            size: PillV2Size.small,
                            onTap: () => Navigator.of(context).pop(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
