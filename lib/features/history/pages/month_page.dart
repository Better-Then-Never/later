import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/l10n.dart';
import '../../../data/models/capsule.dart';
import '../history_actions.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../sheets/place_menu_sheet.dart';
import '../widgets/capsule_rows_sliver.dart';
import '../widgets/history_sections.dart';
import '../widgets/place_chips.dart';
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

  /// Where [month] was spent, as chips: its towns, or (one town) that
  /// town's places; none when there is one place only. A tap opens the
  /// town or the place, a hold its menu.
  static List<PlaceChip> placeChips(
    BuildContext context,
    HistoryView view,
    HistoryMonth month,
  ) {
    PlaceChip chip(
      String name,
      List<Capsule> capsules, {
      required int shade,
      String? town,
    }) {
      void open() => view.push(
        TownPage(town: town ?? name, place: town == null ? null : name),
      );
      return PlaceChip(
        label: name,
        count: capsules.length,
        shade: shade,
        onTap: open,
        onHold: () async {
          final actions = HistoryActions(context);
          final choice = await PlaceMenuSheet.show(
            Navigator.of(context, rootNavigator: true).context,
            name: name,
            town: town,
            shade: shade,
            capsules: capsules,
            waiting: capsules.where((c) => !view.mayOpen(c)).length,
          );
          switch (choice) {
            case PlaceMenuChoice.showOnMap:
              actions.showOnMap(capsules.firstWhere((c) => c.location != null));
            case PlaceMenuChoice.allCapsules:
              open();
            case null:
          }
        },
      );
    }

    if (month.towns.length > 1) {
      // The town with the most capsules first.
      final towns = [...month.towns]
        ..sort((a, b) => b.count.compareTo(a.count));
      return [
        for (final t in towns)
          chip(t.name, t.capsules, shade: view.places.townShade(t.name)),
      ];
    }
    final places = [
      for (final p in view.places.placesOf(month.capsules))
        if (p.name != null) p,
    ];
    if (places.length < 2) return const [];
    places.sort((a, b) => b.count.compareTo(a.count));
    return [
      for (final p in places)
        chip(p.name!, p.capsules, town: p.town, shade: p.shade),
    ];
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
      searchAlways: true,
      scope: (view) => view.index.monthOf(year, month)?.capsules ?? const [],
      body: (context, view) {
        final m = view.index.monthOf(year, month);
        if (m == null) return const GoneFromHistory();
        final chips = placeChips(context, view, m);
        final byPlace = chips.isNotEmpty && m.towns.length <= 1;
        final sides = EdgeInsets.only(
          left: view.padding.left,
          right: view.padding.right,
        );
        return CustomScrollView(
          clipBehavior: Clip.none,
          slivers: [
            if (chips.isNotEmpty)
              SliverPadding(
                padding: const EdgeInsets.only(top: 12, bottom: 2),
                sliver: SliverToBoxAdapter(child: PlaceChips(chips: chips)),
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
                  rowBuilder: (context, i) => view.row(
                    outing.capsules[i],
                    // One town: the rows name its places, as the chips do.
                    where: byPlace
                        ? view.places.placeOf(outing.capsules[i])?.name
                        : null,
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
