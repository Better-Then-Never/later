import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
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
        return _YearGrid(
          view: view,
          year: year,
          months: months,
          onYear: (y) => view.push(YearPage(year: y)),
        );
      },
    );
  }
}

/// The year's squares with what helps through a long year (Figma page 22,
/// "Fast scroll"): the month at the top stays as a small pill, and while
/// the page moves a rail of the years shows at the right. Dragging the
/// rail runs through the year with the month named beside the finger; a
/// tap on another year opens it.
class _YearGrid extends StatefulWidget {
  const _YearGrid({
    required this.view,
    required this.year,
    required this.months,
    required this.onYear,
  });

  final HistoryView view;
  final HistoryYear year;
  final List<HistoryMonth> months;
  final void Function(int year) onYear;

  @override
  State<_YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<_YearGrid> {
  static const _gap = 9.0;
  static const _columns = 4;

  /// The rail stays this long after the page stops.
  static const _linger = Duration(milliseconds: 1500);

  final _scroll = ScrollController();

  /// Where each month's label starts, for the page as laid out.
  List<double> _starts = const [];
  double _labelHeight = 0;

  /// The month at the top of the page.
  final _top = ValueNotifier<int>(0);

  /// The label of the first month has gone under the header.
  final _stuck = ValueNotifier<bool>(false);
  final _rail = ValueNotifier<bool>(false);

  /// Where the finger is on the rail while it drags (the page's y).
  final _finger = ValueNotifier<double?>(null);
  Timer? _hide;
  double _dragFrom = 0;
  double _dragAt = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_moved);
  }

  @override
  void didUpdateWidget(_YearGrid old) {
    super.didUpdateWidget(old);
    if (old.months.length != widget.months.length && _scroll.hasClients) {
      _scroll.jumpTo(0);
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    _scroll.dispose();
    _top.dispose();
    _stuck.dispose();
    _rail.dispose();
    _finger.dispose();
    super.dispose();
  }

  void _moved() {
    final at = _scroll.offset;
    var i = 0;
    // The pill takes the next month's name as its label comes under it.
    while (i + 1 < _starts.length && _starts[i + 1] <= at + _labelHeight - 6) {
      i++;
    }
    _top.value = i;
    _stuck.value = at > _labelHeight - 8;
    // Worth a rail only when there is a way to go.
    final long =
        _scroll.position.maxScrollExtent >
        _scroll.position.viewportDimension * 1.5;
    if (long) {
      _rail.value = true;
      _hide?.cancel();
      if (_finger.value == null) {
        _hide = Timer(_linger, () => _rail.value = false);
      }
    }
  }

  void _dragStart(DragStartDetails d) {
    _hide?.cancel();
    _dragFrom = _scroll.offset;
    _dragAt = d.localPosition.dy;
    _fingerAt(d.globalPosition);
    unawaited(HapticFeedback.selectionClick());
  }

  void _dragUpdate(DragUpdateDetails d, double track) {
    final max = _scroll.position.maxScrollExtent;
    final before = _top.value;
    // The whole year under a drag as long as the page.
    _scroll.jumpTo(
      (_dragFrom + (d.localPosition.dy - _dragAt) / track * max).clamp(0, max),
    );
    _fingerAt(d.globalPosition);
    if (_top.value != before) unawaited(HapticFeedback.selectionClick());
  }

  void _dragEnd() {
    _finger.value = null;
    _hide?.cancel();
    _hide = Timer(_linger, () => _rail.value = false);
  }

  void _fingerAt(Offset global) {
    final box = context.findRenderObject();
    if (box is RenderBox) _finger.value = box.globalToLocal(global).dy;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = l10n.localeName;
    final palette = context.palette;
    final view = widget.view;
    final months = widget.months;
    final sides = EdgeInsets.only(
      left: view.padding.left,
      right: view.padding.right,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final labelHeight = 22 + (scaler.scale(12) * 1.2).ceilToDouble();
    final duration = AppMotion.of(context, AppMotion.fast);
    final years = [for (final y in view.index.years) y.year];
    return LayoutBuilder(
      builder: (context, box) {
        final side =
            (box.maxWidth - sides.horizontal - _gap * (_columns - 1)) /
            _columns;
        final starts = <double>[];
        var at = 0.0;
        for (final m in months) {
          starts.add(at);
          final rows = (m.capsules.length / _columns).ceil();
          at += labelHeight + rows * side + (rows - 1) * _gap;
        }
        _starts = starts;
        _labelHeight = labelHeight;
        return Stack(
          children: [
            CustomScrollView(
              clipBehavior: Clip.none,
              controller: _scroll,
              slivers: [
                for (final m in months) ...[
                  SliverPadding(
                    padding: sides,
                    sliver: SliverToBoxAdapter(
                      child: SizedBox(
                        height: labelHeight,
                        child: Align(
                          alignment: AlignmentDirectional.bottomStart,
                          child: HistoryLabel(
                            '${HistoryWords.monthName(m.month, locale)}'
                            ' · ${m.count}',
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: sides,
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: _columns,
                            mainAxisSpacing: _gap,
                            crossAxisSpacing: _gap,
                          ),
                      itemCount: m.capsules.length,
                      itemBuilder: (context, i) => KeyedSubtree(
                        key: ValueKey(m.capsules[i].id),
                        child: view.tile(m.capsules[i], side),
                      ),
                    ),
                  ),
                ],
                SliverToBoxAdapter(
                  child: SizedBox(height: view.padding.bottom),
                ),
              ],
            ),
            // The month at the top, once its label has gone.
            PositionedDirectional(
              start: sides.left,
              top: 6,
              child: IgnorePointer(
                child: ListenableBuilder(
                  listenable: Listenable.merge([_top, _stuck]),
                  builder: (context, _) {
                    final m = months[_top.value.clamp(0, months.length - 1)];
                    return AnimatedOpacity(
                      opacity: _stuck.value ? 1 : 0,
                      duration: duration,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.surface,
                          borderRadius: BorderRadius.circular(AppRadii.s),
                          boxShadow: AppShadows.card(context),
                        ),
                        child: Text(
                          '${widget.year.year} · '
                                  '${HistoryWords.monthName(m.month, locale)}'
                              .toUpperCase(),
                          style: AppTextStyles.body.copyWith(
                            fontSize: 12,
                            height: 1.2,
                            letterSpacing: 0.8,
                            fontWeight: FontWeight.bold,
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            // The years, while the page moves.
            PositionedDirectional(
              end: 6,
              top: 0,
              bottom: view.padding.bottom,
              child: Center(
                child: ValueListenableBuilder<bool>(
                  valueListenable: _rail,
                  builder: (context, shown, child) => IgnorePointer(
                    ignoring: !shown,
                    child: AnimatedOpacity(
                      opacity: shown ? 1 : 0,
                      duration: duration,
                      child: child,
                    ),
                  ),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onVerticalDragStart: _dragStart,
                    onVerticalDragUpdate: (d) =>
                        _dragUpdate(d, box.maxHeight - view.padding.bottom),
                    onVerticalDragEnd: (_) => _dragEnd(),
                    onVerticalDragCancel: _dragEnd,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: palette.surface,
                        borderRadius: BorderRadius.circular(AppRadii.m),
                        boxShadow: AppShadows.card(context),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final y in years)
                            Semantics(
                              button: y != widget.year.year,
                              selected: y == widget.year.year,
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: y == widget.year.year
                                    ? null
                                    : () => widget.onYear(y),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 44,
                                    minHeight: 30,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '$y',
                                    textScaler: TextScaler.noScaling,
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 12,
                                      height: 1.2,
                                      fontWeight: y == widget.year.year
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: y == widget.year.year
                                          ? palette.accentText
                                          : palette.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // The month beside the finger while the rail drags.
            ListenableBuilder(
              listenable: Listenable.merge([_finger, _top]),
              builder: (context, _) {
                final y = _finger.value;
                if (y == null) return const SizedBox.shrink();
                final m = months[_top.value.clamp(0, months.length - 1)];
                return PositionedDirectional(
                  end: 58,
                  top: (y - 16).clamp(0.0, box.maxHeight - 32),
                  child: IgnorePointer(
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.brandGreen,
                        borderRadius: BorderRadius.circular(AppRadii.m),
                        boxShadow: AppShadows.card(context),
                      ),
                      child: Text(
                        HistoryWords.month(m, locale),
                        textScaler: TextScaler.noScaling,
                        style: AppTextStyles.body.copyWith(
                          fontSize: 13,
                          height: 1.2,
                          fontWeight: FontWeight.bold,
                          color: AppColors.onAccent,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
