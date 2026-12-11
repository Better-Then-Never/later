import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../sheets/month_places_sheet.dart';
import '../widgets/capsule_rows_sliver.dart';
import '../widgets/history_sections.dart';
import 'town_page.dart';

/// One month of "My capsules" (Figma page 22, "One month"): its towns on a
/// thread, then every capsule, the days that follow one another together
/// ("28 to 30 November · Zegrze, Warszawa").
class MonthPage extends StatelessWidget {
  const MonthPage({super.key, required this.year, required this.month});

  final int year;
  final int month;

  /// How many towns a group's label names before "+2".
  static const _townsNamed = 2;

  static String _label(HistoryOuting outing, AppLocalizations l10n) {
    final locale = l10n.localeName;
    final from = outing.from, to = outing.to;
    final String days;
    if (from == null || to == null) {
      days = l10n.historyTodayLabel;
    } else {
      final last = DateFormat('d MMMM', locale).format(to);
      days = from == to ? last : l10n.historyDayRange('${from.day}', last);
    }
    final towns = outing.towns;
    return [
      days,
      if (towns.isNotEmpty)
        [
          ...towns.take(_townsNamed),
          if (towns.length > _townsNamed) '+${towns.length - _townsNamed}',
        ].join(', '),
    ].join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: DateFormat.yMMMM(l10n.localeName).format(DateTime(year, month)),
      subtitle: (view) {
        final m = view.index.monthOf(year, month);
        if (m == null) return null;
        final places = view.places.placesOf(m.capsules).length;
        return [
          l10n.historyCapsulesCount(m.count),
          // "20 places in 6 towns" when a town has several of them.
          if (places > m.towns.length)
            '${l10n.historyPlacesCount(places)} '
                '${l10n.historyInTowns(m.towns.length)}'
          else if (m.towns.isNotEmpty)
            l10n.historyTownsCount(m.towns.length),
        ].join(' · ');
      },
      scope: (view) => view.index.monthOf(year, month)?.capsules ?? const [],
      body: (context, view) {
        final m = view.index.monthOf(year, month);
        if (m == null) return const GoneFromHistory();
        final places = view.places.placesOf(m.capsules).length;
        final sides = EdgeInsets.only(
          left: view.padding.left,
          right: view.padding.right,
        );
        return CustomScrollView(
          clipBehavior: Clip.none,
          slivers: [
            if (m.towns.length > 1 || places > m.towns.length)
              SliverPadding(
                padding: sides.copyWith(top: 14),
                sliver: SliverToBoxAdapter(
                  child: MonthThread(
                    towns: m.towns,
                    // The places the thread has no stop for.
                    more: places > m.towns.length
                        ? places -
                              m.towns.length.clamp(0, MonthThread.maxStops - 1)
                        : null,
                    onTown: (town) => view.push(TownPage(town: town.name)),
                    onMore: () async {
                      final over = Navigator.of(
                        context,
                        rootNavigator: true,
                      ).context;
                      final place = await MonthPlacesSheet.show(
                        over,
                        view: view,
                        month: m,
                      );
                      if (place != null) {
                        unawaited(
                          view.push(
                            TownPage(town: place.town, place: place.name),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            for (final outing in m.outings) ...[
              SliverPadding(
                padding: sides,
                sliver: SliverToBoxAdapter(
                  child: HistoryLabel(_label(outing, l10n)),
                ),
              ),
              SliverPadding(
                padding: sides,
                sliver: CapsuleRowsSliver(
                  count: outing.capsules.length,
                  rowBuilder: (context, i) => view.row(outing.capsules[i]),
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

/// In place of a page whose month or year has no capsules left (the last
/// one was deleted): the page closes.
class GoneFromHistory extends StatefulWidget {
  const GoneFromHistory({super.key});

  @override
  State<GoneFromHistory> createState() => _GoneFromHistoryState();
}

class _GoneFromHistoryState extends State<GoneFromHistory> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).maybePop();
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
