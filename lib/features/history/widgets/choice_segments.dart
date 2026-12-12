import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';

/// One row of choices, one of them green; it scrolls sideways when a
/// language's words do not fit.
class ChoiceSegments<T> extends StatelessWidget {
  const ChoiceSegments({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.padding = const EdgeInsets.symmetric(horizontal: 16),
    this.centered = false,
    this.trailing,
  });

  /// The choices stand in the middle while they fit (a page's header).
  final bool centered;

  /// After the choices (a pill that opens the rest of them).
  final Widget? trailing;

  final List<(T, String)> values;
  final T selected;
  final ValueChanged<T> onChanged;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.of(context, AppMotion.standard);
    final row = Row(
      mainAxisAlignment: centered
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        for (final (value, label) in values)
          Semantics(
            button: true,
            selected: value == selected,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(value),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                child: AnimatedContainer(
                  duration: duration,
                  curve: AppMotion.standardCurve,
                  height: 32,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: value == selected
                        ? AppColors.brandGreen
                        : AppColors.brandGreen.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 14,
                      height: 1.2,
                      fontWeight: value == selected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: value == selected
                          ? AppColors.onAccent
                          : palette.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        if (trailing case final last?) ...[const SizedBox(width: 6), last],
      ],
    );
    if (!centered) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: row,
      );
    }
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: (box.maxWidth - padding.horizontal).clamp(
              0,
              double.infinity,
            ),
          ),
          child: row,
        ),
      ),
    );
  }
}
