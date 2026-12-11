import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../data/models/capsule.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../places/history_places.dart';
import '../widgets/capsule_rows_sliver.dart';
import '../widgets/choice_segments.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';

/// One town of "My capsules" (Figma page 22, "One town"): every capsule
/// left there, month after month; the chips keep one of its places. A row
/// names its place where the other pages name the town.
class TownPage extends StatefulWidget {
  const TownPage({super.key, required this.town, this.place});

  final String town;

  /// The place the chips start on (its name); null: all of them.
  final String? place;

  @override
  State<TownPage> createState() => _TownPageState();
}

class _TownPageState extends State<TownPage> {
  late String? _place = widget.place;

  /// The town's capsules, or those of the chosen place.
  List<Capsule> _of(HistoryView view) {
    final town = view.places.town(widget.town);
    if (town == null) return const [];
    for (final place in town.places) {
      if (place.name != null && place.name == _place) return place.capsules;
    }
    return town.capsules;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: widget.town,
      subtitle: (view) {
        final town = view.places.town(widget.town);
        if (town == null) return null;
        final waiting = town.capsules.where((c) => !view.mayOpen(c)).length;
        return [
          l10n.historyCapsulesCount(town.count),
          if (town.places.length > 1)
            l10n.historyPlacesCount(town.places.length),
          if (waiting > 0) l10n.historyWaitingCount(waiting),
        ].join(' · ');
      },
      scope: _of,
      chips: (context, view) {
        final named = [
          for (final p
              in view?.places.town(widget.town)?.places ??
                  const <HistoryPlace>[])
            if (p.name != null) p,
        ];
        // One place, or none named yet: nothing to choose.
        if (named.length < 2) return const SizedBox.shrink();
        return ChoiceSegments<String?>(
          padding: EdgeInsets.zero,
          values: [
            (null, l10n.historyChipAll),
            for (final p in named)
              (p.name, l10n.historyChipCount(p.name!, p.count)),
          ],
          selected: named.any((p) => p.name == _place) ? _place : null,
          onChanged: (name) => setState(() => _place = name),
        );
      },
      body: (context, view) {
        final capsules = _of(view);
        if (capsules.isEmpty) return const GoneFromHistory();
        final locale = l10n.localeName;
        // By the month they were made in, as the list has them.
        final months = HistoryIndex.of(
          capsules,
          now: view.now,
          mayOpen: view.mayOpen,
        ).months;
        final sides = EdgeInsets.only(
          left: view.padding.left,
          right: view.padding.right,
        );
        return CustomScrollView(
          clipBehavior: Clip.none,
          slivers: [
            for (final m in months) ...[
              SliverPadding(
                padding: sides,
                sliver: SliverToBoxAdapter(
                  child: HistoryLabel(
                    '${HistoryWords.month(m, locale)} · ${m.count}',
                  ),
                ),
              ),
              SliverPadding(
                padding: sides,
                sliver: CapsuleRowsSliver(
                  count: m.capsules.length,
                  rowBuilder: (context, i) {
                    final capsule = m.capsules[i];
                    return view.row(
                      capsule,
                      where: view.places.placeOf(capsule)?.name,
                    );
                  },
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
