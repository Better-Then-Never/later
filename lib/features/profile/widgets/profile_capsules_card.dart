import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../app/shell/selected_page.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../history/own_capsules_store.dart';
import '../../history/widgets/capsule_square.dart';
import '../../history/widgets/history_capsule_row.dart';
import '../../../core/assets/app_assets.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../capsules/opening/capsule_wrap.dart';

/// What the user's capsules add up to: how many, in how many places, how
/// many made with friends (a tap opens My capsules), beside a little stack
/// of the newest ones; and a new capsule.
class ProfileCapsulesCard extends StatelessWidget {
  const ProfileCapsulesCard({super.key});

  /// (capsules, places, made with friends) of [uid] in [capsules]. Places
  /// are cells of about 5 km, as for the Explorer achievement.
  static (int, int, int) countsFor(List<Capsule> capsules, String? uid) {
    var own = 0;
    var together = 0;
    final places = <String>{};
    for (final c in capsules) {
      final mine = c.ownerId == uid;
      if (mine) {
        own++;
        final at = c.location;
        if (at != null) {
          places.add(
            '${(at.latitude * 20).round()}:${(at.longitude * 20).round()}',
          );
        }
      }
      if (c.coAuthors.isNotEmpty) together++;
    }
    return (own, places.length, together);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final uid = context.read<SessionController>().uid;
    final (own, places, together) = context
        .select<OwnCapsulesStore, (int, int, int)>(
          (s) => countsFor(s.capsules, uid),
        );
    final latest = context.select<OwnCapsulesStore, List<Capsule>>(
      (s) => [
        for (final c in s.capsules)
          if (c.ownerId == uid) c,
      ].take(4).toList(),
    );
    // "102 capsules": the number big, the word beside it, in the
    // language's own order.
    final count = '$own';
    final phrase = own == 0
        ? l10n.profileNoCapsules
        : l10n.profileCapsulesCount(own);
    final word = own == 0 ? '' : phrase.replaceFirst(count, '').trim();
    // One line under the count (owner, 13 Dec: the card was too tall and
    // too empty): "in 4 places · 2 with friends".
    final lines = [
      own == 0
          ? l10n.profileNoCapsulesHint
          : l10n.profileCapsulesLine(places, together),
    ];
    // Figma page 18, option 1C (owner, 3 Dec): a little stack of the
    // newest capsules as postcards, the count, where and with whom, and
    // the next capsule as the stack's front square (12 Dec). The card opens My capsules.
    return CardV2(
      child: InkWell(
        onTap: () => selectedPageNotifier.value = AppTabs.history,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
          child: Row(
            children: [
              _PostcardStack(capsules: latest),
              const SizedBox(width: 12),
              Expanded(
                // Centred beside the stack (owner, 3 Dec: the words sat
                // at the top, the cards lower).
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                if (own > 0)
                                  TextSpan(
                                    text: '$count ',
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 22,
                                      height: 1.1,
                                      fontWeight: FontWeight.bold,
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                TextSpan(
                                  text: own > 0 ? word : phrase,
                                  style: AppTextStyles.body.copyWith(
                                    fontSize: own > 0 ? 16 : 17,
                                    fontWeight: own > 0
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                    color: palette.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    for (final line in lines)
                      Text(
                        line,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          height: 1.35,
                          color: palette.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              // In the middle of the card's height (owner, 12 Dec).
              if (own > 0) ...[
                const SizedBox(width: 8),
                Image.asset(AppIcons.goHere, width: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The newest capsules as a small fanned stack of framed squares (owner,
/// 7 Dec: a capsule is its square everywhere), each as in My capsules.
class _PostcardStack extends StatelessWidget {
  const _PostcardStack({required this.capsules});

  final List<Capsule> capsules;

  // Three quarters of the first size (owner, 13 Dec: more compact).
  static const _width = 84.0;
  static const _height = 78.0;

  /// Back to front: where each card sits and how it is turned.
  static const _places = [
    (Offset(3, 13.5), -16.0),
    (Offset(25.5, 7.5), 12.0),
    (Offset(10.5, 4.5), -6.0),
    (Offset(16.5, 12), 4.0),
  ];

  @override
  Widget build(BuildContext context) {
    // The front card is the next capsule to make; the three behind it
    // are the newest ones, the newest nearest.
    final cards = capsules.take(3).toList().reversed.toList();
    final n = _places.length;
    return SizedBox(
      width: _width,
      height: _height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < n; i++)
            Positioned(
              left: _places[i].$1.dx,
              top: _places[i].$1.dy,
              child: Transform.rotate(
                angle: _places[i].$2 * math.pi / 180,
                child: i == n - 1
                    ? _NewCard(latest: capsules.firstOrNull)
                    : _Card(
                        capsule: i < n - 1 - cards.length
                            ? null
                            : cards[i - (n - 1 - cards.length)],
                        // Without capsules: soft colours.
                        fallback: const [
                          CapsuleColor.orange,
                          CapsuleColor.yellow,
                          CapsuleColor.green,
                        ][i],
                      ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.capsule, required this.fallback});

  final Capsule? capsule;
  final CapsuleColor fallback;

  /// The photo's square inside the white frame.
  static const _side = 48.0;

  @override
  Widget build(BuildContext context) {
    final c = capsule;
    final colour = CapsuleWrap.pinColorOf(c?.color ?? fallback);
    final soft = Color.alphaBlend(
      colour.withValues(alpha: 0.35),
      context.palette.surface,
    );
    return Container(
      width: _side + 6,
      height: _side + 6,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: context.palette.shadowCard,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // The capsule as everywhere: the author's square when it is open,
      // its wrapping or map while it waits (owner, 7 Dec: never the tall
      // photo, never a waiting capsule's photo).
      child: c != null
          ? CapsuleSquare(
              capsule: c,
              standing: capsuleStandingAt(context, c, DateTime.now()),
              now: DateTime.now(),
              size: _side,
              radius: 4,
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: ColoredBox(color: soft),
            ),
    );
  }
}

/// The next capsule to make, on top of the stack: an empty framed square
/// with a plus; a tap opens the camera (owner, 12 Dec: instead of the
/// "New capsule" pill).
class _NewCard extends StatelessWidget {
  const _NewCard({required this.latest});

  /// The newest capsule: its square, blurred and darkened, lies under the
  /// plus (Artem, 13 Dec: the green square fell out of the card's colours).
  /// Null without capsules: the soft green square stays.
  final Capsule? latest;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: context.l10n.profileNewCapsule,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () => AppRoutes.toCamera(context),
        child: Container(
          width: _Card._side + 6,
          height: _Card._side + 6,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(6),
            boxShadow: [
              BoxShadow(
                color: palette.shadowCard,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (latest case final c?) ...[
                  ImageFiltered(
                    imageFilter: ui.ImageFilter.blur(
                      sigmaX: 5,
                      sigmaY: 5,
                      tileMode: TileMode.clamp,
                    ),
                    child: CapsuleSquare(
                      capsule: c,
                      standing: capsuleStandingAt(context, c, DateTime.now()),
                      now: DateTime.now(),
                      size: _Card._side,
                      radius: 0,
                    ),
                  ),
                  const ColoredBox(color: AppColors.mediaShade),
                ] else
                  ColoredBox(color: palette.accentSoft),
                Center(
                  child: CustomPaint(
                    size: const Size.square(16),
                    painter: _PlusPainter(
                      latest == null ? palette.accentText : AppColors.onMedia,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A plus with rounded ends (owner, 13 Dec).
class _PlusPainter extends CustomPainter {
  const _PlusPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final c = size.center(Offset.zero), r = size.width / 2 - 1.5;
    canvas
      ..drawLine(c.translate(-r, 0), c.translate(r, 0), paint)
      ..drawLine(c.translate(0, -r), c.translate(0, r), paint);
  }

  @override
  bool shouldRepaint(_PlusPainter old) => old.color != color;
}
