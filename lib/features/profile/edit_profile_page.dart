import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/router/app_page_route.dart';
import '../../app/session/session_controller.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/user_profile.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/profile_image_cache.dart';
import '../../shared/widgets/page_header.dart';
import '../../shared/widgets/v2/card_v2.dart';
import '../settings/pages/about_settings_page.dart';
import '../settings/pages/home_town_settings_page.dart';
import '../settings/pages/name_settings_page.dart';
import '../settings/pages/username_settings_page.dart';
import 'postcard/own_postcard.dart';
import 'profile_image_editor.dart';
import 'stamp/stamp_sheet.dart';
import 'widgets/edit_profile_image.dart';

/// Edit profile (Profile v4, Figma page 14 `7188:1035`): the postcard as
/// others see it, live and tappable, then the details on it. Each change
/// saves on its own (no Save button to forget).
class EditProfilePage extends StatelessWidget {
  const EditProfilePage({super.key});

  Future<void> _image(BuildContext context, ProfileImageKind kind) async {
    final uid = context.read<SessionController>().uid;
    if (uid == null) return;
    final l10n = context.l10n;
    final editor = ProfileImageEditor(
      uid: uid,
      kind: kind,
      images: context.read<ImageStorageRepository>(),
      cache: context.read<ProfileImageCache>(),
    );
    final cover = kind == ProfileImageKind.background;
    await editProfileImage(
      context,
      editor,
      title: cover ? l10n.profileBackgroundTitle : l10n.profilePictureTitle,
      deleteLabel: cover
          ? l10n.profileBackgroundDelete
          : l10n.profilePictureDelete,
      successMessage: cover
          ? l10n.profileBackgroundUpdated
          : l10n.profilePictureUpdated,
    );
    editor.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final profile = context.select<SessionController, UserProfile?>(
      (s) => s.profile,
    );
    void push(Widget page) => Navigator.of(context).push(appRoute<void>(page));
    final stamp = profile?.stamp ?? const ProfileStampStyle();
    final about = profile?.about.trim() ?? '';
    final town = profile?.homeTown.trim() ?? '';

    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PageHeaderV2(
              title: l10n.editProfileTitle,
              onBack: () => Navigator.pop(context),
              backLabel: l10n.commonBack,
            ),
            ExpandedUnderHeader(
              child: ListView(
                clipBehavior: Clip.none,
                padding: EdgeInsets.fromLTRB(
                  0,
                  8,
                  0,
                  MediaQuery.paddingOf(context).bottom + 24,
                ),
                children: [
                  // A preview: the rows below change it (owner, 3 Dec).
                  const IgnorePointer(
                    child: OwnPostcard(open: false, preview: true),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        GroupLabelV2(l10n.editProfileAboutYou),
                        CardV2Rows(
                          indent: 16,
                          children: [
                            RowV2(
                              title: l10n.settingsName,
                              value: profile?.name,
                              onTap: () => push(const NameSettingsPage()),
                            ),
                            RowV2(
                              title: l10n.settingsUsername,
                              value: profile == null
                                  ? null
                                  : '@${profile.username}',
                              onTap: () => push(const UsernameSettingsPage()),
                            ),
                            RowV2(
                              title: l10n.settingsAbout,
                              subtitle: about.isEmpty ? null : about,
                              value: about.isEmpty ? l10n.editProfileAdd : null,
                              onTap: () => push(const AboutSettingsPage()),
                            ),
                            RowV2(
                              title: l10n.editProfileHomeTown,
                              value: town.isEmpty ? l10n.editProfileAdd : town,
                              onTap: () => push(const HomeTownSettingsPage()),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        GroupLabelV2(l10n.editProfileYourPostcard),
                        CardV2Rows(
                          indent: 16,
                          children: [
                            RowV2(
                              title: l10n.editProfileCover,
                              value: l10n.editProfileChange,
                              onTap: () =>
                                  _image(context, ProfileImageKind.background),
                            ),
                            RowV2(
                              title: l10n.editProfilePhoto,
                              value: l10n.editProfileChange,
                              onTap: () =>
                                  _image(context, ProfileImageKind.profile),
                            ),
                            RowV2(
                              title: l10n.editProfileStamp,
                              value: l10n.editProfileStampValue(
                                StampSheet.shapeName(context, stamp.shape),
                                StampSheet.colourName(context, stamp.color),
                              ),
                              onTap: () =>
                                  StampSheet.show(context, actions: false),
                            ),
                          ],
                        ),
                      ],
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
