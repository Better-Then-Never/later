import 'package:flutter/material.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../places/history_places.dart';
import '../sheets/town_places_sheet.dart';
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
        final chosen = named.where((p) => p.name == _place).firstOrNull;
        // Many places: "All", one place (the chosen one, else the one with
        // the most capsules) and a pill to the rest (owner, 12 Dec).
        final few = named.length <= 2;
        final shown = few ? named : [chosen ?? named.first];
        return ChoiceSegments<String?>(
          padding: EdgeInsets.zero,
          centered: true,
          values: [
            (null, l10n.historyChipAll),
            for (final p in shown)
              (p.name, l10n.historyChipCount(p.name!, p.count)),
          ],
          selected: chosen?.name,
          onChanged: (name) => setState(() => _place = name),
          trailing: few
              ? null
              : _OtherPlacesPill(
                  label: l10n.historyOtherPlaces(named.length - 1),
                  onTap: () async {
                    final pick = await TownPlacesSheet.show(
                      Navigator.of(context, rootNavigator: true).context,
                      town: widget.town,
                      places: named,
                      selected: chosen?.name,
                      waiting: (p) =>
                          p.capsules.where((c) => !view!.mayOpen(c)).length,
                    );
                    if (pick != null && mounted) {
                      setState(() => _place = pick.name);
                    }
                  },
                ),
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

/// "Other places 36 ⌄": the white pill that opens the town's places.
class _OtherPlacesPill extends StatelessWidget {
  const _OtherPlacesPill({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          height: 32,
          padding: const EdgeInsets.only(left: 14, right: 8),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  height: 1.2,
                  fontWeight: FontWeight.bold,
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(width: 2),
              Chevron(color: palette.icon),
            ],
          ),
        ),
      ),
    );
  }
}
