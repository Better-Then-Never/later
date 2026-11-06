import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/buttons/default_icon_button.dart';
import '../../../shared/widgets/buttons/go_back_button.dart';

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

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final person = Row(
      children: [
        avatar(screen.width * 0.06),
        SizedBox(width: screen.width * 0.03),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.pageTitle(
                  context,
                ).copyWith(fontSize: screen.height * 0.028),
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
    return Container(
      decoration: BoxDecoration(
        color: context.palette.surface,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(AppRadii.l),
          bottomRight: Radius.circular(AppRadii.l),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        16,
        screen.height * 0.04,
        16,
        screen.height * 0.012,
      ),
      child: Row(
        children: [
          GoBackButton(context: context),
          SizedBox(width: screen.width * 0.04),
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
          DefaultIconButton(
            onTap: onMenu,
            assetPath: AppIcons.messagesChatMenu,
            semanticLabel: context.l10n.messagesChatOptions,
            size: screen.width * 0.12,
          ),
        ],
      ),
    );
  }
}
