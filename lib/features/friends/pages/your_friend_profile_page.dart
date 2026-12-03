import '../../passport/passport_book.dart';
import 'package:flutter/material.dart';
import 'package:later/app/router/app_routes.dart';
import 'package:later/app/session/session_controller.dart';
import 'package:later/core/assets/app_assets.dart';
import 'package:later/core/theme/app_colors.dart';
import 'package:later/data/models/capsule.dart';
import 'package:later/features/profile/postcard/postcard_scaffold.dart';
import 'package:later/features/profile/postcard/profile_postcard.dart';
import 'package:later/features/profile/postcard/user_postcard.dart';
import 'package:later/features/profile/share/sharing_service.dart';
import 'package:later/features/friends/widgets/friend_options_modal.dart';
import 'package:later/features/friends/widgets/profile/friend_capsules_strip.dart';
import 'package:later/core/l10n/l10n.dart';
import 'package:later/core/config/feature_flags.dart';
import 'package:later/data/models/user_profile.dart';
import 'package:later/features/achievements/achievements_view.dart';
import 'package:later/features/users/user_directory.dart';
import 'package:later/features/world/world_page.dart';
import 'package:later/shared/widgets/v2/card_v2.dart';
import 'package:provider/provider.dart';

/// A friend's profile (Profile v4, Figma page 13 `7185:4831`): their
/// postcard with their stamp, then Open chat and Send a capsule well below
/// their words, their capsules, their Passport and their achievements.
class YourFriendProfilePage extends StatelessWidget {
  final String friendUid;

  const YourFriendProfilePage({super.key, required this.friendUid});

  @override
  Widget build(BuildContext context) {
    final friend = context.select<UserDirectory, UserProfile?>(
      (d) => d.profile(friendUid),
    );
    final l10n = context.l10n;
    final first = (friend?.name ?? '').split(' ').first;
    final stats = friend?.stats;

    return PostcardScaffold(
      postcard: (context, open, morph) =>
          UserPostcard(userId: friendUid, open: open, morph: morph),
      leading: PostcardIconButton(
        asset: AppIcons.goBackCircle,
        label: l10n.commonBack,
        onTap: () => Navigator.pop(context),
      ),
      buttons: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PostcardIconButton(
            asset: AppIcons.share,
            label: l10n.friendsShareProfile,
            onTap: () => SharingService.shareUserProfile(
              context: context,
              userId: friendUid,
            ),
          ),
          PostcardIconButton(
            asset: AppIcons.openMenu,
            label: MaterialLocalizations.of(context).showMenuTooltip,
            onTap: () => FriendOptionsModal.show(context, friendUid),
          ),
        ],
      ),
      body: [
        // Clear of their words (they touched in v2).
        const SizedBox(height: 16),
        CardV2Rows(
          children: [
            RowV2(
              iconPath: AppIcons.sendMessage,
              title: l10n.friendsOpenChat,
              onTap: () => AppRoutes.toChat(context, friendUid),
            ),
            RowV2(
              iconPath: AppIcons.sendCapsule,
              title: l10n.friendsSendCapsule,
              onTap: () => AppRoutes.toCamera(
                context,
                privacy: CapsulePrivacy.private,
                recipientId: friendUid,
              ),
            ),
          ],
        ),
        SectionTitleV2(
          first.isEmpty
              ? l10n.friendsFriendCapsulesTitle
              : l10n.profileFriendCapsules(first),
        ),
        FriendCapsulesStrip(friendUid: friendUid),
        SectionTitleV2(l10n.profilePlacesSection),
        PassportSource(
          tag: 'passport-row-$friendUid',
          child: CardV2(
            child: RowV2(
              leading: Image.asset(
                AppIcons.capsuleLocation,
                width: 28,
                height: 28,
                color: AppColors.brandGreen,
              ),
              title: first.isEmpty
                  ? l10n.worldTitle
                  : l10n.profileFriendPassport(first),
              subtitle: stats == null
                  ? null
                  : l10n.profileCountriesTowns(
                      l10n.profileCountries(stats.countries),
                      l10n.profileTowns(stats.cities),
                    ),
              // Their closed passport grows out of the row; its cover
              // opens at You and <friend>.
              onTap: () => Navigator.of(context).push(
                WorldPage.route(
                  uid: friendUid,
                  viewerUid: context.read<SessionController>().uid,
                  heroTag: 'passport-row-$friendUid',
                ),
              ),
            ),
          ),
        ),
        // Shown when the friend shares them (Settings > Privacy).
        if (FeatureFlags.achievements &&
            friend != null &&
            friend.showAchievements) ...[
          SectionTitleV2(l10n.achievementsTitle),
          AchievementsPanel(profile: friend),
        ],
      ],
    );
  }
}
