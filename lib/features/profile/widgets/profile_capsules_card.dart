import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_routes.dart';
import '../../../app/session/session_controller.dart';
import '../../../app/shell/selected_page.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../history/own_capsules_store.dart';
import '../../history/widgets/capsule_square.dart';
import '../../history/widgets/history_capsule_row.dart';
import '../../../core/assets/app_assets.dart';
import '../../../shared/widgets/pill_v2.dart';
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
    final lines = own == 0
        ? [l10n.profileNoCapsulesHint]
        : [
            for (final part
                in l10n.profileCapsulesLine(places, together).split('·'))
              part.trim(),
          ];
    // Figma page 18, option 1C (owner, 3 Dec): a little stack of the
    // newest capsules as postcards, the count, where and with whom, and
    // one "New capsule" pill. The card opens My capsules.
    return CardV2(
      child: InkWell(
        onTap: () => selectedPageNotifier.value = AppTabs.history,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
          child: Row(
            children: [
              _PostcardStack(capsules: latest),
              const SizedBox(width: 14),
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
                                      fontSize: 24,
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
                        if (own > 0) Image.asset(AppIcons.goHere, width: 20),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final line in lines)
                      Text(
                        line,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          height: 1.35,
                          color: palette.textSecondary,
                        ),
                      ),
                    const SizedBox(height: 10),
                    Semantics(
                      label: l10n.profileNewCapsule,
                      excludeSemantics: true,
                      child: SizedBox(
                        width: double.infinity,
                        child: PillV2(
                          label: '+  ${l10n.profileNewCapsule}',
                          kind: own == 0 ? PillV2Kind.solid : PillV2Kind.soft,
                          onTap: () => AppRoutes.toCamera(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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

  static const _width = 112.0;
  static const _height = 104.0;

  /// Back to front: where each card sits and how it is turned.
  static const _places = [
    (Offset(4, 18), -16.0),
    (Offset(34, 10), 12.0),
    (Offset(14, 6), -6.0),
    (Offset(22, 16), 4.0),
  ];

  @override
  Widget build(BuildContext context) {
    final cards = capsules.reversed.toList();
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
                child: _Card(
                  capsule: i < n - cards.length
                      ? null
                      : cards[i - (n - cards.length)],
                  // Without capsules: soft colours.
                  fallback: const [
                    CapsuleColor.orange,
                    CapsuleColor.yellow,
                    CapsuleColor.green,
                    CapsuleColor.blue,
                  ][i],
                  front: i == n - 1,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.capsule,
    required this.fallback,
    this.front = false,
  });

  final Capsule? capsule;
  final CapsuleColor fallback;

  /// The card on top.
  final bool front;

  /// The photo's square inside the white frame.
  static const _side = 64.0;

  @override
  Widget build(BuildContext context) {
    final c = capsule;
    final colour = CapsuleWrap.pinColorOf(c?.color ?? fallback);
    final soft = Color.alphaBlend(
      colour.withValues(alpha: 0.35),
      context.palette.surface,
    );
    return Container(
      width: _side + 8,
      height: _side + 8,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(8),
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
              radius: 5,
            )
          : ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: ColoredBox(
                color: soft,
                // No capsules yet: the front card waits for the first.
                child: front
                    ? Center(
                        child: Text(
                          '+',
                          style: AppTextStyles.body.copyWith(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: context.palette.surface,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
    );
  }
}
