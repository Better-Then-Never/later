import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../app/router/app_page_route.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../data/models/capsule.dart';
import '../../../shared/widgets/page_header.dart';
import '../../../shared/widgets/v2/card_v2.dart';
import '../../capsules/opening/capsule_locks.dart';
import '../favorites_store.dart';
import '../history_actions.dart';
import '../history_index.dart';
import '../own_capsules_store.dart';
import '../widgets/capsule_rows_sliver.dart';
import '../widgets/history_capsule_row.dart';
import '../widgets/history_sections.dart';
import '../widgets/history_skeleton.dart';

enum _Kind { month, waiting, year, years }

/// A page under "My capsules": every capsule of one month (by day), every
/// waiting one (by how soon), every capsule of one year (by month), or the
/// other years to choose from. The rows come as they scroll in.
class HistoryListPage extends StatefulWidget {
  const HistoryListPage.month({
    super.key,
    required int this.year,
    required int this.month,
  }) : _kind = _Kind.month;

  const HistoryListPage.waiting({super.key})
    : _kind = _Kind.waiting,
      year = null,
      month = null;

  const HistoryListPage.year({super.key, required int this.year})
    : _kind = _Kind.year,
      month = null;

  const HistoryListPage.years({super.key})
    : _kind = _Kind.years,
      year = null,
      month = null;

  final _Kind _kind;
  final int? year;
  final int? month;

  @override
  State<HistoryListPage> createState() => _HistoryListPageState();
}

class _HistoryListPageState extends State<HistoryListPage> {
  DateTime _now = DateTime.now();
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && TickerMode.of(context)) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final store = context.watch<OwnCapsulesStore>();
    final favorites = context.watch<FavoritesStore>();
    final locks = CapsuleLocks.maybeOf(context);
    final now = _now;
    final index = store.isLoaded
        ? HistoryIndex.of(
            store.capsules,
            now: now,
            mayOpen: (c) =>
                locks?.mayOpen(c, now) ?? (c.isOpen(now) && !c.opensHere),
          )
        : null;
    final month = widget._kind == _Kind.month
        ? index?.monthOf(widget.year!, widget.month!)
        : null;
    final year = widget._kind == _Kind.year
        ? index?.yearOf(widget.year!)
        : null;

    final title = switch (widget._kind) {
      _Kind.month => DateFormat.yMMMM(
        locale,
      ).format(DateTime(widget.year!, widget.month!)),
      _Kind.waiting => l10n.historyWaitingTitle,
      _Kind.year => '${widget.year}',
      _Kind.years => l10n.historyOtherYears,
    };

    // Label and capsules of every group, in the page's order.
    final groups = <(String, List<Capsule>)>[
      if (index != null)
        ...switch (widget._kind) {
          _Kind.month => [
            for (final day in month?.days ?? const <HistoryDay>[])
              (
                day.date == null
                    ? l10n.historyTodayLabel
                    : DateFormat.MMMMEEEEd(locale).format(day.date!),
                day.capsules,
              ),
          ],
          _Kind.waiting => [
            for (final (group, label) in [
              (WaitingGroup.thisWeek, l10n.historyWaitingThisWeek),
              (WaitingGroup.thisMonth, l10n.historyWaitingThisMonth),
              (WaitingGroup.later, l10n.historyWaitingLater),
              (WaitingGroup.whenThere, l10n.historyWaitingWhenThere),
            ])
              (label, index.waitingIn(group, now)),
          ],
          _Kind.year => [
            for (final m in year?.months ?? const <HistoryMonth>[])
              (
                '${HistoryWords.monthName(m.month, locale)} · '
                    '${HistoryWords.monthCounts(m, l10n)}',
                m.capsules,
              ),
          ],
          _Kind.years => const [],
        },
    ].where((g) => g.$2.isNotEmpty).toList();

    final actions = HistoryActions(context);
    final bottom = MediaQuery.viewPaddingOf(context).bottom + 24;
    return Scaffold(
      backgroundColor: context.palette.background,
      body: Column(
        children: [
          PageHeaderV2(
            title: title,
            onBack: () => Navigator.of(context).maybePop(),
            backLabel: l10n.commonBack,
          ),
          Expanded(
            child: index == null
                ? const HistorySkeleton(today: false, rows: 6)
                : widget._kind == _Kind.years
                ? ListView(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, bottom),
                    children: [
                      CardV2Rows(
                        indent: 16,
                        children: [
                          // The newest year is the main page's.
                          for (final y in index.years.skip(1))
                            RowV2(
                              title: '${y.year}',
                              value: l10n.historyCapsulesCount(y.count),
                              onTap: () => Navigator.of(context).push(
                                appRoute<void>(
                                  HistoryListPage.year(year: y.year),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  )
                : CustomScrollView(
                    slivers: [
                      if (month != null && month.towns.length > 1)
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                          sliver: SliverToBoxAdapter(
                            child: MonthThread(towns: month.towns),
                          ),
                        ),
                      for (final (label, capsules) in groups) ...[
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: SliverToBoxAdapter(
                            child: HistoryLabel(label),
                          ),
                        ),
                        SliverPadding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          sliver: CapsuleRowsSliver(
                            count: capsules.length,
                            rowBuilder: (context, i) {
                              final capsule = capsules[i];
                              return HistoryCapsuleRow(
                                key: ValueKey(capsule.id),
                                capsule: capsule,
                                now: now,
                                isFavorite: favorites.isFavorite(capsule.id),
                                onFavoriteTap: () =>
                                    actions.toggleFavorite(capsule),
                                onTap: () => actions.showOnMap(capsule),
                                waitingForWifi: store.waitingForWifi,
                              );
                            },
                          ),
                        ),
                      ],
                      SliverToBoxAdapter(child: SizedBox(height: bottom)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
