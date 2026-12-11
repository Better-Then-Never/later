import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../history_index.dart';
import 'capsule_square.dart';
import 'history_capsule_row.dart';

/// Words of "My capsules" that several of its pages write the same way.
abstract final class HistoryWords {
  /// "December 2026".
  static String month(HistoryMonth month, String locale) =>
      DateFormat.yMMMM(locale).format(month.date);

  /// "December": the month on its own.
  static String monthName(int month, String locale) =>
      DateFormat.LLLL(locale).format(DateTime(2000, month));

  /// "Dec".
  static String monthShort(int month, String locale) =>
      DateFormat.LLL(locale).format(DateTime(2000, month));

  /// "1 024".
  static String number(int value, String locale) =>
      NumberFormat.decimalPattern(locale).format(value);

  /// "9 capsules, 3 towns" ("9 capsules" when no town is known).
  static String monthCounts(HistoryMonth month, AppLocalizations l10n) => [
    l10n.historyCapsulesCount(month.count),
    if (month.towns.isNotEmpty) l10n.historyTownsCount(month.towns.length),
  ].join(', ');
}

/// A small grey label above a card of "My capsules" (36 dp: more room above
/// than under), with an optional green note at its right.
class HistoryLabel extends StatelessWidget {
  const HistoryLabel(this.text, {super.key, this.note});

  final String text;
  final String? note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: GroupLabelV2(
      text,
      trailing: note == null
          ? null
          : Text(
              note!,
              style: AppTextStyles.body.copyWith(
                fontSize: 12,
                height: 1.2,
                // Grey: it says how the list is ordered, it is not a link.
                color: context.palette.textSecondary,
              ),
            ),
    ),
  );
}

/// A card of capsule rows with hairlines from the text on, and under them
/// an optional row that leads to all of them ("See all 37 waiting").
class CapsuleRowsCard extends StatelessWidget {
  const CapsuleRowsCard({
    super.key,
    required this.rows,
    this.more,
    this.onMore,
  });

  final List<Widget> rows;
  final String? more;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final divider = context.palette.divider;
    return CardV2(
      child: Column(
        children: [
          for (final (i, row) in rows.indexed) ...[
            if (i > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: HistoryCapsuleRow.dividerIndent,
                color: divider,
              ),
            row,
          ],
          if (more case final words?) ...[
            Divider(height: 1, thickness: 1, color: divider),
            MoreRow(words, onTap: onMore),
          ],
        ],
      ),
    );
  }
}

/// "Show all 31 from November": the row that ends a card and leads to the
/// rest. Drawn as the page's other rows that lead somewhere ("The whole of
/// 2026"): black words from the left, the arrow at the right edge (owner,
/// 11 Dec: the centred green words did not look like the app).
class MoreRow extends StatelessWidget {
  const MoreRow(this.words, {super.key, this.onTap, this.arrow = true});

  final String words;
  final VoidCallback? onTap;

  /// False for a row that shows more in place, not another page.
  final bool arrow;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  words,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.body.copyWith(
                    fontSize: 14,
                    height: 1.2,
                    fontWeight: FontWeight.bold,
                    color: context.palette.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (arrow)
                Image.asset(
                  AppIcons.goHere,
                  width: 16,
                  height: 16,
                  excludeFromSemantics: true,
                )
              else
                Chevron(color: context.palette.icon),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A month as a trip: its towns as pins on a thread, in the order the user
/// came to them, each with its name under it. At most [maxStops] stops;
/// with more towns the last stop says how many more there are.
class MonthThread extends StatelessWidget {
  const MonthThread({
    super.key,
    required this.towns,
    this.onTown,
    this.onMore,
    this.more,
  });

  final List<HistoryTown> towns;

  /// What the last stop counts ("+15": the month's other places); the
  /// thread then ends with it even when every town fits. Null: the towns
  /// that do not fit.
  final int? more;
  final void Function(HistoryTown town)? onTown;
  final VoidCallback? onMore;

  static const maxStops = 6;
  static const _edge = 24.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final crowded = towns.length > maxStops || (more ?? 0) > 0;
    final shown = crowded ? towns.take(maxStops - 1).toList() : towns;
    final stops = shown.length + (crowded ? 1 : 0);
    final label = AppTextStyles.body.copyWith(
      fontSize: 10,
      height: 1.1,
      fontWeight: FontWeight.bold,
      color: palette.textSecondary,
    );
    return SizedBox(
      height: 40,
      child: LayoutBuilder(
        builder: (context, box) {
          final width = box.maxWidth;
          final step = stops < 2 ? 0.0 : (width - _edge * 2) / (stops - 1);
          // Each name gets the room of its stop, the ends a little less.
          final room = stops < 2 ? width : step;
          Widget stop(int i, Widget mark, String name, VoidCallback? onTap) {
            final x = _edge + step * i;
            final left = (x - room / 2).clamp(0.0, width - room);
            return Positioned(
              left: left,
              width: room,
              top: 0,
              bottom: 0,
              child: Semantics(
                button: onTap != null,
                label: name,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onTap,
                  child: Stack(
                    children: [
                      Positioned(
                        left: x - left - 12,
                        top: 0,
                        child: Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: palette.background,
                            shape: BoxShape.circle,
                          ),
                          child: mark,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 26,
                        child: Align(
                          alignment: Alignment(
                            room <= 0
                                ? 0
                                : ((x - left) / room * 2 - 1).clamp(-1.0, 1.0),
                            0,
                          ),
                          child: Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textScaler: TextScaler.noScaling,
                            style: label,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Stack(
            children: [
              if (stops > 1)
                Positioned(
                  left: _edge,
                  right: _edge,
                  top: 11.25,
                  height: 1.5,
                  child: ColoredBox(
                    color: palette.textSecondary.withValues(alpha: 0.6),
                  ),
                ),
              for (final (i, town) in shown.indexed)
                stop(
                  i,
                  Image.asset(
                    // The colour of the first capsule left there.
                    AppIcons.capsulePin(town.capsules.last.color.name),
                    width: 20,
                    height: 20,
                  ),
                  town.name,
                  onTown == null ? null : () => onTown!(town),
                ),
              if (crowded)
                stop(
                  stops - 1,
                  OverflowBox(
                    maxWidth: 48,
                    child: Container(
                      height: 24,
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '+${more ?? towns.length - shown.length}',
                        textScaler: TextScaler.noScaling,
                        style: label.copyWith(
                          fontSize: 13,
                          color: palette.accentText,
                        ),
                      ),
                    ),
                  ),
                  '',
                  onMore,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A row of the "Other months" card: a title, a grey line under it and a
/// mark at the right (an arrow, or a chevron that turns when it is open).
class HistoryLinkRow extends StatelessWidget {
  const HistoryLinkRow({
    super.key,
    required this.title,
    required this.hint,
    required this.onTap,
    this.open,
  });

  final String title;
  final String hint;
  final VoidCallback onTap;

  /// Null: an arrow (it leads to a page). Else a chevron, up while open.
  final bool? open;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 16,
                        height: 1.2,
                        fontWeight: FontWeight.bold,
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Text(
                      hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (open case final isOpen?)
                AnimatedRotation(
                  turns: isOpen ? 0.5 : 0,
                  duration: AppMotion.of(context, AppMotion.standard),
                  curve: AppMotion.standardCurve,
                  child: Chevron(color: palette.icon),
                )
              else
                Image.asset(
                  AppIcons.goHere,
                  width: 16,
                  height: 16,
                  excludeFromSemantics: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small chevron pointing down, in the icons' rounded stroke.
class Chevron extends StatelessWidget {
  const Chevron({super.key, required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 16,
    height: 16,
    child: CustomPaint(painter: _ChevronPainter(color)),
  );
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final c = size.center(Offset.zero);
    canvas.drawPath(
      Path()
        ..moveTo(c.dx - 5, c.dy - 2.5)
        ..lineTo(c.dx, c.dy + 2.5)
        ..lineTo(c.dx + 5, c.dy - 2.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(_ChevronPainter old) => old.color != color;
}

/// The twelve months of a year as squares, four in a row: each with a photo
/// from it, its short name and how many capsules it has. A month with none
/// is grey and cannot be tapped.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.year,
    required this.now,
    required this.cover,
    required this.onMonth,
    this.sayNone = false,
    this.padding = const EdgeInsets.fromLTRB(12, 4, 12, 14),
  });

  /// "none" beside the name of a month without capsules (the picker).
  final bool sayNone;
  final EdgeInsets padding;

  final HistoryYear year;
  final DateTime now;

  /// The capsule a month shows and how it stands (never a waiting
  /// capsule's photo).
  final ({Capsule capsule, CapsuleStanding standing}) Function(
    HistoryMonth month,
  )
  cover;
  final void Function(HistoryMonth month) onMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = context.l10n.localeName;
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = 9.0;
          final side = (box.maxWidth - gap * 3) / 4;
          Widget cell(int number) {
            final month = year.monthOf(number);
            final name = HistoryWords.monthShort(number, locale);
            final label = Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.clip,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: month == null
                          ? palette.textFaint
                          : palette.textPrimary,
                    ),
                  ),
                ),
                if (month != null || sayNone) ...[
                  const SizedBox(width: 4),
                  Text(
                    month == null ? context.l10n.historyNone : '${month.count}',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12,
                      height: 1.2,
                      color: palette.textSecondary,
                    ),
                  ),
                ],
              ],
            );
            final Widget square;
            if (month == null) {
              square = Container(
                width: side,
                height: side,
                decoration: BoxDecoration(
                  color: palette.surfaceMuted.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(14),
                ),
              );
            } else {
              final shown = cover(month);
              square = CapsuleSquare(
                capsule: shown.capsule,
                standing: shown.standing,
                now: now,
                size: side,
                radius: 14,
              );
            }
            return SizedBox(
              width: side,
              child: Semantics(
                button: month != null,
                enabled: month != null,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: month == null ? null : () => onMonth(month),
                  child: Column(
                    children: [square, const SizedBox(height: 4), label],
                  ),
                ),
              ),
            );
          }

          return Column(
            children: [
              for (var row = 0; row < 3; row++) ...[
                if (row > 0) const SizedBox(height: 12),
                Row(
                  children: [
                    for (var col = 0; col < 4; col++) ...[
                      if (col > 0) const SizedBox(width: gap),
                      cell(row * 4 + col + 1),
                    ],
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// "2026 ⌄": the small grey pill that names a year and opens the years.
class YearPill extends StatelessWidget {
  const YearPill({super.key, required this.year, this.onTap});

  final int year;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 28,
          padding: const EdgeInsets.only(left: 12, right: 8),
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: BorderRadius.circular(AppRadii.header),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$year',
                style: AppTextStyles.body.copyWith(
                  fontSize: 13,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 2),
                Chevron(color: palette.icon),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A pin on a small grey circle: the mark of a town or a place.
class PinCircle extends StatelessWidget {
  const PinCircle({super.key, required this.color, this.size = 40});

  /// The capsule colour whose pin shows.
  final CapsuleColor color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.palette.background,
      shape: BoxShape.circle,
    ),
    child: Image.asset(
      AppIcons.capsulePin(color.name),
      width: size * 0.55,
      height: size * 0.55,
      excludeFromSemantics: true,
    ),
  );
}
