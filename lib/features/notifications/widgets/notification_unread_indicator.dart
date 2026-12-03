import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';

/// Not seen yet: a small brand-green dot at the row's end (owner, 3 Dec:
/// the row is no longer tinted blue).
class NotificationUnreadIndicator extends StatelessWidget {
  final bool isRead;

  const NotificationUnreadIndicator({super.key, required this.isRead});

  @override
  Widget build(BuildContext context) {
    if (isRead) return const SizedBox(width: 8);
    return Container(
      width: 9,
      height: 9,
      margin: const EdgeInsets.only(left: 8),
      decoration: const BoxDecoration(
        color: AppColors.brandGreen,
        shape: BoxShape.circle,
      ),
    );
  }
}

/// While selecting: an empty circle, or a green one with a white tick.
class NotificationSelectCheck extends StatelessWidget {
  const NotificationSelectCheck({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(left: 10),
      child: AnimatedContainer(
        duration: AppMotion.of(context, AppMotion.fast),
        curve: AppMotion.standardCurve,
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.brandGreen : Colors.transparent,
          border: Border.all(
            color: selected ? AppColors.brandGreen : palette.textTertiary,
            width: 1.5,
          ),
        ),
        child: selected
            ? Padding(
                padding: const EdgeInsets.all(5),
                child: Image.asset(
                  AppIcons.profileDone,
                  color: AppColors.onAccent,
                ),
              )
            : null,
      ),
    );
  }
}
