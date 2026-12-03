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
import '../../../core/assets/app_assets.dart';
import '../../../shared/widgets/v2/card_v2.dart';

/// What the user's capsules add up to: how many, in how many places, how
/// many made with friends (a tap opens My capsules); and a new capsule for
/// friends or for everyone.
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
    // Owner, 3 Dec: the capsules as a row like the others (a tap opens My
    // capsules), and under a hairline the two new capsules, each half of
    // the card wide so the whole half is the button.
    return CardV2(
      child: Column(
        children: [
          RowV2(
            iconPath: AppIcons.navbarHistory,
            title: own == 0
                ? l10n.profileNoCapsules
                : l10n.profileCapsulesCount(own),
            subtitle: own == 0
                ? l10n.profileNoCapsulesHint
                : l10n.profileCapsulesLine(places, together),
            onTap: own == 0
                ? null
                : () => selectedPageNotifier.value = AppTabs.history,
          ),
          Divider(height: 1, thickness: 1, color: palette.divider),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _NewCapsule(
                    label: l10n.profileNewForFriends,
                    semantics:
                        '${l10n.profileNewCapsule}: ${l10n.profileNewForFriends}',
                    onTap: () => AppRoutes.toCamera(
                      context,
                      privacy: CapsulePrivacy.friends,
                    ),
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: palette.divider),
                Expanded(
                  child: _NewCapsule(
                    label: l10n.profileNewForEveryone,
                    semantics:
                        '${l10n.profileNewCapsule}: ${l10n.profileNewForEveryone}',
                    onTap: () => AppRoutes.toCamera(
                      context,
                      privacy: CapsulePrivacy.public,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One half of the card's bottom: "+ For friends", green, all of it a button.
class _NewCapsule extends StatelessWidget {
  const _NewCapsule({
    required this.label,
    required this.semantics,
    required this.onTap,
  });

  final String label;
  final String semantics;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.body.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.bold,
      color: context.palette.accentText,
    );
    return Semantics(
      button: true,
      label: semantics,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 46),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Center(
              child: Text(
                '+  $label',
                textAlign: TextAlign.center,
                style: style,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
