import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../shared/widgets/app_sheets.dart';

/// The sheets of "My capsules" (Figma page 22): white, from the bottom
/// edge, a grabber, a 22 dp title with an optional grey line, then
/// [child]. As tall as what is in it; it scrolls on a short screen.
class HistorySheet extends StatelessWidget {
  const HistorySheet({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.footer,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  /// Stays at the bottom while [child] scrolls (the sheet's buttons).
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final screen = MediaQuery.sizeOf(context);
    return Container(
      constraints: BoxConstraints(
        maxHeight: screen.height - MediaQuery.viewPaddingOf(context).top - 24,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppSheets.radius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: SheetHandle.v2()),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(
                  fontSize: 22,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
            ),
            if (subtitle case final words?)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
                child: Text(
                  words,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 13,
                    height: 1.2,
                    color: palette.textSecondary,
                  ),
                ),
              ),
            Flexible(child: SingleChildScrollView(child: child)),
            ?footer,
          ],
        ),
      ),
    );
  }
}

/// A button at the bottom of the sheet, 48 dp: green, or white with a
/// grey edge.
class HistorySheetButton extends StatelessWidget {
  const HistorySheetButton({
    super.key,
    required this.label,
    required this.onTap,
    required this.solid,
  });

  final String label;
  final VoidCallback onTap;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: Material(
        color: solid ? AppColors.brandGreen : palette.surface,
        shape: StadiumBorder(
          side: solid
              ? BorderSide.none
              : BorderSide(color: palette.divider, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 48,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.body.copyWith(
                fontSize: 14,
                height: 1.2,
                fontWeight: FontWeight.bold,
                color: solid ? AppColors.onAccent : palette.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
