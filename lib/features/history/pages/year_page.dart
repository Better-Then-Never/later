import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../history_index.dart';
import '../history_scaffold.dart';
import '../sheets/month_picker_sheet.dart';
import '../widgets/history_sections.dart';
import 'month_page.dart';

/// A whole year of "My capsules" (Figma page 22, "The whole year"): every
/// capsule as a square, four in a row, month after month. A tap on the
/// title lists the years; the months are a rail at the right edge.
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
  /// The year shown: the menu under the title changes it in place (owner,
  /// 12 Dec: each choice was a new page, and Back went through them all).
  late int _year = widget.year;

  /// The years, plainly: a small menu under the title (owner, 12 Dec: no
  /// sheet with cards).
  Future<void> _pickYear(HistoryView view) async {
    final palette = context.palette;
    final over = Navigator.of(context, rootNavigator: true).context;
    final size = MediaQuery.sizeOf(over);
    const width = 132.0;
    final top = MediaQuery.viewPaddingOf(over).top + 46;
    final picked = await showMenu<int>(
      context: over,
      color: palette.surface,
      surfaceTintColor: palette.surface,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      constraints: const BoxConstraints(minWidth: width, maxWidth: width),
      position: RelativeRect.fromLTRB(
        (size.width - width) / 2,
        top,
        (size.width - width) / 2,
        0,
      ),
      items: [
        for (final y in view.index.years)
          PopupMenuItem<int>(
            value: y.year,
            height: 44,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${y.year}',
                    style: AppTextStyles.body.copyWith(
                      fontSize: 17,
                      height: 1.2,
                      fontWeight: y.year == _year
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                if (y.year == _year)
                  Image.asset(
                    AppIcons.profileDone,
                    width: 20,
                    height: 20,
                    color: AppColors.brandGreen,
                  ),
              ],
            ),
          ),
      ],
    );
    if (picked != null && picked != _year && mounted) {
      setState(() => _year = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HistoryScaffold(
      title: '$_year',
      onTitleTap: (context, view) =>
          view.index.years.length < 2 ? null : () => _pickYear(view),
      subtitle: (view) {
        final year = view.index.yearOf(_year);
        if (year == null) return null;
        final waiting = year.capsules.where((c) => !view.mayOpen(c)).length;
        final towns = year.townCount;
        return [
          l10n.historyCapsulesCount(year.count),
          if (towns > 0) l10n.historyTownsCount(towns),
          if (waiting > 0) l10n.historyStillWaiting(waiting),
        ].join(' · ');
      },
      scope: (view) => [...?view.index.yearOf(_year)?.capsules],
      body: (context, view) {
        final year = view.index.yearOf(_year);
        if (year == null) return const GoneFromHistory();
        // Another year starts at its top.
        return _YearGrid(
          key: ValueKey(year.year),
          view: view,
          year: year,
          months: year.months,
        );
      },
    );
  }
}

/// The year's squares with what helps through a long year: the month at
/// the top stays as a small pill, and the year's months stand as a rail at
/// the right edge, as the letters of a phone's contacts do (owner, 12 Dec:
/// in place of the header's chips). A tap or a drag on the rail goes to
/// the month under the finger, named beside it.
class _YearGrid extends StatefulWidget {
  const _YearGrid({
    super.key,
    required this.view,
    required this.year,
    required this.months,
  });

  final HistoryView view;
  final HistoryYear year;
  final List<HistoryMonth> months;

  @override
  State<_YearGrid> createState() => _YearGridState();
}

class _YearGridState extends State<_YearGrid> {
  static const _gap = 9.0;
  static const _columns = 4;

  /// The rail: its width with the room beside it, and a month's height.
  static const _railRoom = 38.0;
  static const _railStep = 26.0;

  final _scroll = ScrollController();

  /// Where each month's label starts, for the page as laid out.
  List<double> _starts = const [];
  double _labelHeight = 0;

  /// The month at the top of the page.
  final _top = ValueNotifier<int>(0);

  /// The month the rail marks: [_top], but the last one at the page's end.
  final _mark = ValueNotifier<int>(0);

  /// The label of the first month has gone under the header.
  final _stuck = ValueNotifier<bool>(false);

  /// Where the finger is on the rail while it drags (the page's y).
  final _finger = ValueNotifier<double?>(null);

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
    _scroll.dispose();
    _top.dispose();
    _mark.dispose();
    _stuck.dispose();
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
    // The rail's month. The year's last months never reach the top, so
    // over the last screen of the page the line that is read moves from
    // the top of the screen to its bottom: at the end the rail is on the
    // last month (owner, 12 Dec: it stayed on May).
    final position = _scroll.position;
    final max = position.maxScrollExtent;
    final screen = position.viewportDimension;
    final from = (max - screen).clamp(0.0, max);
    final part = max <= from ? 0.0 : ((at - from) / (max - from)).clamp(0, 1);
    final line = at + _labelHeight - 6 + part * screen;
    var j = 0;
    while (j + 1 < _starts.length && _starts[j + 1] <= line) {
      j++;
    }
    _mark.value = j;
  }

  /// The finger on the rail, [dy] from its top: to that month.
  void _railAt(double dy, Offset global) {
    final months = widget.months;
    final i = (dy / _railStep).floor().clamp(0, months.length - 1);
    final before = _top.value;
    if (_scroll.hasClients && i < _starts.length) {
      _scroll.jumpTo(_starts[i].clamp(0.0, _scroll.position.maxScrollExtent));
    }
    // The year's last months may not reach the top: the finger's month.
    _top.value = i;
    _mark.value = i;
    _fingerAt(global);
    if (i != before) unawaited(HapticFeedback.selectionClick());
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
    // More than one month: the rail has its own room beside the squares.
    final rail = months.length > 1;
    final sides = EdgeInsets.only(
      left: view.padding.left,
      right: rail ? _railRoom : view.padding.right,
    );
    final scaler = MediaQuery.textScalerOf(context);
    final labelHeight = 22 + (scaler.scale(12) * 1.2).ceilToDouble();
    final duration = AppMotion.of(context, AppMotion.fast);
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
            // The year's months, at the right edge.
            if (rail)
              PositionedDirectional(
                end: 4,
                top: 0,
                bottom: view.padding.bottom,
                child: Center(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) =>
                        _railAt(d.localPosition.dy, d.globalPosition),
                    onTapUp: (_) => _finger.value = null,
                    onTapCancel: () => _finger.value = null,
                    onVerticalDragStart: (d) =>
                        _railAt(d.localPosition.dy, d.globalPosition),
                    onVerticalDragUpdate: (d) =>
                        _railAt(d.localPosition.dy, d.globalPosition),
                    onVerticalDragEnd: (_) => _finger.value = null,
                    onVerticalDragCancel: () => _finger.value = null,
                    child: ValueListenableBuilder<int>(
                      valueListenable: _mark,
                      builder: (context, top, _) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (i, m) in months.indexed)
                            Semantics(
                              button: true,
                              selected: i == top,
                              label: HistoryWords.monthName(m.month, locale),
                              excludeSemantics: true,
                              child: SizedBox(
                                width: 32,
                                height: _railStep,
                                child: Center(
                                  child: AnimatedContainer(
                                    duration: duration,
                                    height: 20,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: i == top
                                          ? AppColors.brandGreen
                                          : AppColors.brandGreen.withValues(
                                              alpha: 0,
                                            ),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      HistoryWords.monthShort(m.month, locale),
                                      maxLines: 1,
                                      overflow: TextOverflow.clip,
                                      softWrap: false,
                                      textScaler: TextScaler.noScaling,
                                      style: AppTextStyles.body.copyWith(
                                        fontSize: 11,
                                        height: 1.2,
                                        fontWeight: FontWeight.bold,
                                        color: i == top
                                            ? AppColors.onAccent
                                            : palette.textSecondary,
                                      ),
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
            // The month beside the finger while the rail drags.
            ListenableBuilder(
              listenable: Listenable.merge([_finger, _top]),
              builder: (context, _) {
                final y = _finger.value;
                if (y == null) return const SizedBox.shrink();
                final m = months[_top.value.clamp(0, months.length - 1)];
                return PositionedDirectional(
                  end: 46,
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
