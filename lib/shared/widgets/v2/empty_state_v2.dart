import 'package:flutter/material.dart';

import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../motion/idle_float.dart';
import '../../loading/later_loading.dart';
import '../user/user_row_skeleton.dart';
import 'card_v2.dart';

/// Nothing here yet (Figma "EmptyState"): a card with one of the app's
/// icons floating over a title and, under it, what will appear here.
class EmptyStateV2 extends StatelessWidget {
  const EmptyStateV2({
    super.key,
    required this.iconPath,
    required this.title,
    this.hint,
    this.action,
  });

  final String iconPath;
  final String title;
  final String? hint;

  /// Under the hint: the one thing to do about it (a PillV2).
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return CardV2(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      child: Column(
        children: [
          IdleFloat(child: Image.asset(iconPath, width: 56, height: 56)),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.body.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: palette.textPrimary,
            ),
          ),
          if (hint case final hint?) ...[
            const SizedBox(height: 4),
            Text(
              hint,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                height: 1.3,
                color: palette.textSecondary,
              ),
            ),
          ],
          if (action case final action?) ...[
            const SizedBox(height: 12),
            action,
          ],
        ],
      ),
    );
  }
}

/// A card of [rows] placeholder people while a list loads (Figma "Skeleton
/// card"): never a blank page, never "empty" before the answer is in.
class SkeletonCardV2 extends StatelessWidget {
  const SkeletonCardV2({super.key, this.rows = 6});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // One shimmer over all the rows, inside the card.
    return ExcludeSemantics(
      child: CardV2Rows(
        children: [
          for (var i = 0; i < rows; i++)
            SkeletonShimmer(
              child: UserRowSkeleton(screenWidth: width, shimmer: false),
            ),
        ],
      ),
    );
  }
}
