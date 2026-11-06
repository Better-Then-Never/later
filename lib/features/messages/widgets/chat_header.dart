import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/page_header.dart';

/// White header like every page: back, the friend's stamp and name (or
/// the group's), a line under the name (typing, members, muted), menu.
/// With [onProfile], the stamp and the name open the friend's profile
/// (C-01, Figma page 15 `7215:8718`).
class ChatHeader extends StatelessWidget {
  const ChatHeader({
    super.key,
    required this.avatar,
    required this.title,
    required this.subtitle,
    required this.onMenu,
    this.onProfile,
  });

  /// The picture for a given radius (a stamp of twice that, or a group's).
  final Widget Function(double radius) avatar;
  final String title;
  final Widget? subtitle;
  final VoidCallback onMenu;
  final VoidCallback? onProfile;

  /// The row under the status bar (Figma `7215:8718`: 70 dp).
  static const rowHeight = 70.0;

  /// The stamp (Figma: 40 dp), as a radius for [avatar].
  static const avatarRadius = 20.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final person = Row(
      children: [
        avatar(avatarRadius),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 17,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              AnimatedSize(
                duration: AppMotion.of(context, AppMotion.standard),
                curve: AppMotion.standardCurve,
                alignment: Alignment.topLeft,
                child: subtitle ?? const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ],
    );
    // The back arrow and the menu where every page header has them
    // (PageHeaderV2: 16 dp from the screen's edges).
    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      padding: EdgeInsets.only(top: MediaQuery.viewPaddingOf(context).top),
      child: SizedBox(
        height: rowHeight,
        child: Row(
          children: [
            const SizedBox(width: PageHeaderV2.edgeInset),
            Semantics(
              button: true,
              label: context.l10n.commonBack,
              excludeSemantics: true,
              child: InkResponse(
                onTap: () => Navigator.maybePop(context),
                radius: 24,
                child: SizedBox(
                  width: 48,
                  height: PageHeaderV2.buttonHeight,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        left: PageHeaderV2.contentInset,
                      ),
                      child: Image.asset(AppIcons.goBack, width: 30),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: onProfile == null
                  ? person
                  : Semantics(
                      button: true,
                      hint: context.l10n.messagesViewProfile,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: onProfile,
                        child: person,
                      ),
                    ),
            ),
            PageHeaderIconButton(
              assetPath: AppIcons.messagesChatMenu,
              label: context.l10n.messagesChatOptions,
              onTap: onMenu,
              size: 30,
            ),
            const SizedBox(width: PageHeaderV2.edgeInset),
          ],
        ),
      ),
    );
  }
}
