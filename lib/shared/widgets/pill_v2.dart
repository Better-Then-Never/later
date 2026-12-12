import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';
import '../motion/app_motion_widgets.dart';
import '../loading/later_loading.dart';

/// How a [PillV2] is filled: solid green for the one main action, soft
/// green for a secondary one, outlined for the rest.
/// [neutral] is the grey one with dark words, for the second action beside
/// a solid one (owner, 12 Dec: green once, no pale mint).
enum PillV2Kind { solid, soft, outline, neutral }

/// The two pill sizes: small 28 dp (13 bold), medium 36 dp (15 bold).
enum PillV2Size { small, medium }

/// The pill of the v2 design (Figma "Pill v2"): one family for buttons with
/// words on cards and sheets. Green text is `accentText` (4.5:1).
class PillV2 extends StatelessWidget {
  const PillV2({
    super.key,
    required this.label,
    this.onTap,
    this.kind = PillV2Kind.solid,
    this.size = PillV2Size.medium,
    this.danger = false,
    this.busy = false,
  });

  final String label;

  /// Null: shown, not pressable (a status such as "Locked").
  final VoidCallback? onTap;
  final PillV2Kind kind;
  final PillV2Size size;

  /// Red instead of green: the action deletes something.
  final bool danger;

  /// Working: a small spinner instead of the words, and no taps.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final small = size == PillV2Size.small;
    final height = small ? 28.0 : 36.0;
    final accent = danger ? AppColors.danger : palette.accentText;
    final color = switch (kind) {
      PillV2Kind.solid => AppColors.onAccent,
      PillV2Kind.neutral => danger ? AppColors.danger : palette.textPrimary,
      PillV2Kind.soft || PillV2Kind.outline => accent,
    };
    final pill = Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: small ? 12 : 16),
      decoration: BoxDecoration(
        color: switch (kind) {
          PillV2Kind.solid => danger ? AppColors.danger : AppColors.brandGreen,
          PillV2Kind.soft => palette.accentSoft,
          PillV2Kind.outline => null,
          PillV2Kind.neutral => palette.pill,
        },
        borderRadius: BorderRadius.circular(height / 2),
        border: kind == PillV2Kind.outline
            ? Border.all(color: accent, width: 1.5)
            : null,
      ),
      // As wide as its words (a Container with an alignment would fill
      // the room it is given).
      // Busy: the Later dots in the words' colour, the pill keeping the
      // words' width (Figma "Loading states", rule 4).
      child: Center(
        widthFactor: 1,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Visibility(
              visible: !busy,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: kAppFontFamily,
                  fontSize: small ? 13 : 15,
                  fontWeight: FontWeight.bold,
                  height: 1,
                  color: color,
                ),
              ),
            ),
            if (busy) LoaderDots(color: color, dot: small ? 4 : 5),
          ],
        ),
      ),
    );
    final tap = onTap;
    if (tap == null || busy) return pill;
    return Semantics(
      button: true,
      child: AppPressable(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: tap,
          child: pill,
        ),
      ),
    );
  }
}
