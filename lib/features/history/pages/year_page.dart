import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../sheets/month_picker_sheet.dart';
import '../widgets/choice_segments.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';

/// A whole year of "My capsules" (Figma page 22, "The whole year"): every
/// capsule as a square, four in a row, month after month. The pill opens
/// the years and months; the chips keep one month.
class YearPage extends StatefulWidget {
  const YearPage({super.key, required this.year});

  final int year;

  /// Opens what the picker gave: a month's page, or another year's.
  static void openPick(HistoryView view, MonthPick? pick, {int? from}) {
    if (pick == null) return;
    if (pick.month case final month?) {
      view.push(MonthPage(year: pick.year, month: month));
    } else if (pick.year != from) {
      view.push(YearPage(year: pick.year));
    }
  }

  @override
  State<YearPage> createState() => _YearPageState();
}

class _YearPageState extends State<YearPage> {
  /// The month the chips keep; null: all of them.
  int? _month;

  BuildContext get _over => Navigator.of(context, rootNavigator: true).context;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    return HistoryScaffold(
      title: '${widget.year}',
      subtitle: (view) {
        final year = view.index.yearOf(widget.year);
        if (year == null) return null;
        final waiting = year.capsules.where((c) => !view.mayOpen(c)).length;
        final towns = year.townCount;
        return [
          l10n.historyCapsulesCount(year.count),
          if (towns > 0) l10n.historyTownsCount(towns),
          if (waiting > 0) l10n.historyStillWaiting(waiting),
        ].join(' · ');
      },
      scope: (view) => [...?view.index.yearOf(widget.year)?.capsules],
      chips: (context, view) {
        final year = view?.index.yearOf(widget.year);
        return Row(
          children: [
            YearPill(
              year: widget.year,
              onTap: view == null
                  ? null
                  : () async {
                      final pick = await MonthPickerSheet.show(
                        _over,
                        view: view,
                        year: widget.year,
                      );
                      if (mounted) {
                        YearPage.openPick(view, pick, from: widget.year);
                      }
                    },
            ),
            const SizedBox(width: 6),
            Expanded(
              child: ChoiceSegments<int?>(
                padding: EdgeInsets.zero,
                values: [
                  (null, l10n.historyChipAll),
                  for (final m in year?.months ?? const <HistoryMonth>[])
                    (
                      m.month,
                      l10n.historyChipCount(
                        HistoryWords.monthShort(m.month, locale),
                        m.count,
                      ),
                    ),
                ],
                selected: year?.monthOf(_month ?? 0) == null ? null : _month,
                onChanged: (m) => setState(() => _month = m),
              ),
            ),
          ],
        );
      },
      body: (context, view) {
        final year = view.index.yearOf(widget.year);
        if (year == null) return const GoneFromHistory();
        final kept = year.monthOf(_month ?? 0);
        final months = kept == null ? year.months : [kept];
        final sides = EdgeInsets.only(
          left: view.padding.left,
          right: view.padding.right,
        );
        return CustomScrollView(
          slivers: [
            for (final m in months) ...[
              SliverPadding(
                padding: sides,
                sliver: SliverToBoxAdapter(
                  child: HistoryLabel(
                    '${HistoryWords.monthName(m.month, locale)} · ${m.count}',
                  ),
                ),
              ),
              SliverPadding(
                padding: sides,
                sliver: SliverGrid.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 9,
                    crossAxisSpacing: 9,
                  ),
                  itemCount: m.capsules.length,
                  itemBuilder: (context, i) => LayoutBuilder(
                    builder: (context, box) => KeyedSubtree(
                      key: ValueKey(m.capsules[i].id),
                      child: view.tile(m.capsules[i], box.maxWidth),
                    ),
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(child: SizedBox(height: view.padding.bottom)),
          ],
        );
      },
    );
  }
}
