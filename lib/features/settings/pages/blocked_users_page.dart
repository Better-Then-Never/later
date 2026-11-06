import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/user_profile.dart';
import '../../../shared/motion/idle_float.dart';
import '../../../shared/widgets/options/options_section.dart';
import '../../../shared/widgets/pill_v2.dart';
import '../../../shared/widgets/user/user_list_tile.dart';
import '../../../shared/widgets/user/user_row_skeleton.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../friends/friends_store.dart';
import '../../friends/widgets/block_user.dart';
import '../../users/user_directory.dart';
import '../widgets/settings_scaffold.dart';

/// People the user blocked, with a way to unblock each.
class BlockedUsersPage extends StatelessWidget {
  const BlockedUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final blocked = context.select<FriendsStore, List<String>>(
      (s) => s.blocked.toList()..sort(),
    );
    final l10n = context.l10n;
    return SettingsScaffold(
      title: l10n.settingsBlockedUsers,
      description: l10n.settingsBlockedDescription,
      children: [
        if (blocked.isEmpty)
          _EmptyCard(
            title: l10n.settingsBlockedEmpty,
            hint: l10n.settingsBlockedEmptyHint,
          )
        else
          OptionsSection(
            children: [for (final uid in blocked) _BlockedRow(uid: uid)],
          ),
      ],
    );
  }
}

class _BlockedRow extends StatelessWidget {
  const _BlockedRow({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final user = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(uid),
    );
    final resolved = context.select<UserDirectory, bool>(
      (d) => d.isResolved(uid),
    );
    final busy = context.select<FriendsStore, bool>((s) => s.isBusy(uid));
    if (!resolved) return UserRowSkeleton(screenWidth: screenWidth);
    return UserListTile(
      uid: uid,
      name: user?.name ?? context.l10n.settingsDeletedAccount,
      username: user?.username ?? '',
      screenWidth: screenWidth,
      trailing: PillV2(
        label: busy
            ? context.l10n.settingsUnblocking
            : context.l10n.settingsUnblock,
        kind: PillV2Kind.outline,
        size: PillV2Size.small,
        onTap: busy ? null : () => unblockUser(context, uid),
      ),
    );
  }
}

/// Nobody blocked: the empty state on a card (a 64 dp disc with a Material
/// glyph as a placeholder until the owner draws one, the title, the hint).
class _EmptyCard extends StatelessWidget {
  const _EmptyCard({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      child: CardV2(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        child: Column(
          children: [
            IdleFloat(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: palette.background,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.group, size: 30, color: palette.icon),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                height: 1.35,
                color: palette.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
