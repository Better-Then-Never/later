import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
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

/// The months of a year that have capsules, as squares, four in a row:
/// each with a photo from it, its short name and how many capsules it has.
/// The months with none are one grey line under the squares (owner,
/// 12 Dec: an empty grey square said nothing), those still to come left
/// out.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.year,
    required this.now,
    required this.cover,
    required this.onMonth,
    this.padding = const EdgeInsets.fromLTRB(12, 4, 12, 14),
  });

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
    final l10n = context.l10n;
    final locale = l10n.localeName;
    // January first, as a calendar has them.
    final months = year.months.reversed.toList();
    final last = year.year == now.year ? now.month : 12;
    final empty = [
      for (var m = 1; m <= last; m++)
        if (year.monthOf(m) == null) HistoryWords.monthName(m, locale),
    ];
    return Padding(
      padding: padding,
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = 9.0;
          final side = (box.maxWidth - gap * 3) / 4;
          Widget cell(HistoryMonth month) {
            final shown = cover(month);
            return SizedBox(
              width: side,
              child: Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onMonth(month),
                  child: Column(
                    children: [
                      CapsuleSquare(
                        capsule: shown.capsule,
                        standing: shown.standing,
                        now: now,
                        size: side,
                        radius: 14,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              HistoryWords.monthShort(month.month, locale),
                              maxLines: 1,
                              overflow: TextOverflow.clip,
                              style: AppTextStyles.body.copyWith(
                                fontSize: 13,
                                height: 1.2,
                                fontWeight: FontWeight.bold,
                                color: palette.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${month.count}',
                            style: AppTextStyles.body.copyWith(
                              fontSize: 12,
                              height: 1.2,
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: gap,
                runSpacing: 12,
                children: [for (final m in months) cell(m)],
              ),
              if (empty.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
                  child: Text(
                    l10n.historyNoCapsulesIn(empty.join(', ')),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 12,
                      height: 1.3,
                      color: palette.textSecondary,
                    ),
                  ),
                ),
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

/// A coloured dot with the icons' dark outline: the mark of a town or a
/// place, each its own colour. Not a pin: the rows' pins say the colour of
/// a capsule (owner, 12 Dec: the two read as the same thing).
class PlaceDot extends StatelessWidget {
  const PlaceDot({super.key, required this.shade, this.size = 10});

  /// Which of the places' colours (`PlacesIndex.townShade`, or a place's
  /// `shade`): [AppColors.placeShade].
  final int shade;
  final double size;

  static Color colorOf(int shade) => AppColors.placeShade(shade);

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: colorOf(shade),
      shape: BoxShape.circle,
      border: Border.all(
        color: context.palette.textPrimary,
        width: (size * 0.14).clamp(1.2, 3.0),
      ),
    ),
  );
}

/// A [PlaceDot] on a small grey circle: a town or a place in a list.
class PinCircle extends StatelessWidget {
  const PinCircle({super.key, required this.shade, this.size = 40});

  final int shade;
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
    child: PlaceDot(shade: shade, size: size * 0.4),
  );
}
