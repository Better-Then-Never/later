import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/motion/app_motion_widgets.dart';

/// One chip of [PlaceChips]: a town or a place with how many capsules.
class PlaceChip {
  const PlaceChip({
    required this.label,
    required this.count,
    required this.color,
    required this.onTap,
    this.onHold,
  });

  final String label;
  final int count;

  /// The capsule colour whose pin the chip shows.
  final CapsuleColor color;
  final VoidCallback onTap;
  final VoidCallback? onHold;
}

/// Where a month was spent (Figma page 24, A): its towns, or the places of
/// its one town, as white chips with a pin and a count. The row swipes
/// sideways when they do not fit and stands in the middle when they do
/// (owner, 12 Dec; it replaced the thread of pins that ended in "+1").
class PlaceChips extends StatelessWidget {
  const PlaceChips({super.key, required this.chips, this.sides = 16});

  final List<PlaceChip> chips;

  /// Room at the row's ends.
  final double sides;

  static const height = 34.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: sides),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: box.maxWidth - sides * 2),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (i, chip) in chips.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  AppPressable(
                    child: Semantics(
                      button: true,
                      label: '${chip.label}, ${chip.count}',
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: chip.onTap,
                        onLongPress: chip.onHold,
                        child: Container(
                          height: height,
                          padding: const EdgeInsets.only(left: 9, right: 13),
                          decoration: BoxDecoration(
                            color: palette.surface,
                            borderRadius: BorderRadius.circular(height / 2),
                            border: Border.all(color: palette.divider),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                AppIcons.capsulePin(chip.color.name),
                                width: 16,
                                height: 16,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                chip.label,
                                maxLines: 1,
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 13,
                                  height: 1.2,
                                  fontWeight: FontWeight.bold,
                                  color: palette.textPrimary,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                '${chip.count}',
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 13,
                                  height: 1.2,
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
