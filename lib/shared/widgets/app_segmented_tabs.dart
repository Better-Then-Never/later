import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text_styles.dart';

/// A small choice between a few views, in the look of the notifications tabs
/// (F-41: the requests page had its own outlined pills): the chosen one is a
/// green pill with white bold text, the others plain text. The green pill
/// slides from the old choice to the new one (owner, 3 Dec: the same on
/// every page with these tabs; the pages under them are an `AppTabPager`).
class AppSegmentedTabs extends StatefulWidget {
  const AppSegmentedTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.position,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  /// Where the pages under the tabs are, in tabs (from `AppTabPager`): the
  /// pill is between two tabs as the pages are, and the tab it is nearest
  /// is the one written as chosen. Given this, the pill never animates by
  /// itself; the pages move it.
  final ValueListenable<double>? position;

  @override
  State<AppSegmentedTabs> createState() => _AppSegmentedTabsState();
}

class _AppSegmentedTabsState extends State<AppSegmentedTabs> {
  final _row = GlobalKey();
  final _pills = <GlobalKey>[];

  /// Each pill's place in the row, once laid out: the green one slides
  /// between them. Until then the chosen pill paints its own green.
  List<Rect>? _rects;

  /// The tab the pages are nearest to ([AppSegmentedTabs.position]).
  int? _near;

  int get _chosen =>
      (_near ?? widget.selected).clamp(0, widget.labels.length - 1);

  void _moved() {
    final near = widget.position?.value.round();
    if (near != _near && mounted) setState(() => _near = near);
  }

  @override
  void initState() {
    super.initState();
    widget.position?.addListener(_moved);
    _near = widget.position?.value.round();
  }

  @override
  void didUpdateWidget(AppSegmentedTabs old) {
    super.didUpdateWidget(old);
    if (widget.position != old.position) {
      old.position?.removeListener(_moved);
      widget.position?.addListener(_moved);
      _near = widget.position?.value.round();
    }
  }

  @override
  void dispose() {
    widget.position?.removeListener(_moved);
    super.dispose();
  }

  /// The pill between the two tabs the pages are between.
  Rect _between(List<Rect> rects, double position) {
    final last = rects.length - 1;
    final at = position.clamp(0.0, last.toDouble());
    final i = at.floor().clamp(0, last);
    final j = (i + 1).clamp(0, last);
    return Rect.lerp(rects[i], rects[j], at - i)!;
  }

  void _measure() {
    if (!mounted) return;
    final row = _row.currentContext?.findRenderObject() as RenderBox?;
    if (row == null || !row.hasSize) return;
    final rects = <Rect>[];
    for (final key in _pills) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) return;
      rects.add(box.localToGlobal(Offset.zero, ancestor: row) & box.size);
    }
    final old = _rects;
    final same =
        old != null &&
        old.length == rects.length &&
        [
          for (var i = 0; i < rects.length; i++)
            (old[i].topLeft - rects[i].topLeft).distance < 0.5 &&
                (old[i].width - rects[i].width).abs() < 0.5,
        ].every((v) => v);
    if (!same) setState(() => _rects = rects);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final duration = AppMotion.of(context, AppMotion.emphasized);
    while (_pills.length < widget.labels.length) {
      _pills.add(GlobalKey());
    }
    _pills.length = widget.labels.length;
    // Words change width (counts, the chosen one in bold): measure again.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    final rects = _rects;
    final sliding = rects != null && rects.length == widget.labels.length;
    // Centred while the pills fit; scrolls sideways when a language's words
    // are too long for them to (four filters in Spanish, a narrow phone).
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Center(
            child: Stack(
              key: _row,
              children: [
                if (sliding && widget.position != null)
                  ValueListenableBuilder<double>(
                    valueListenable: widget.position!,
                    builder: (context, position, _) => Positioned.fromRect(
                      rect: _between(rects, position),
                      child: const _GreenPill(),
                    ),
                  )
                else if (sliding)
                  AnimatedPositioned.fromRect(
                    rect: rects[_chosen],
                    duration: duration,
                    curve: AppMotion.emphasizedCurve,
                    child: const _GreenPill(),
                  ),
                _pillsRow(palette, duration, paintChosen: !sliding),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// How wide [label] is in bold, as the chosen tab writes it.
  static double _boldWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontFamily: kAppFontFamily,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width.ceilToDouble();
  }

  Widget _pillsRow(
    AppPalette palette,
    Duration duration, {
    required bool paintChosen,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, label) in widget.labels.indexed)
          Padding(
            // Close together (owner, 3 Dec: the gaps were too big).
            padding: const EdgeInsets.symmetric(horizontal: 1),
            child: Semantics(
              button: true,
              selected: i == _chosen,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onChanged(i),
                // Taps land 6 dp above and below the 32 dp pill too: a
                // 44 dp target in the same 48 dp row (D-24).
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Container(
                    key: _pills[i],
                    // Exactly 32 dp (44 with the taps' margin), the words
                    // centred: nothing is cut in a 44 dp header slot
                    // (owner, 3 Dec: "Suggested" lost its descenders).
                    height: 32,
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: paintChosen && i == _chosen
                        ? const BoxDecoration(
                            color: AppColors.brandGreen,
                            borderRadius: BorderRadius.all(Radius.circular(25)),
                          )
                        : null,
                    // Every tab is as wide as its words in bold, chosen or
                    // not, so choosing one moves no other (owner, 11 Dec:
                    // the gaps changed with the choice).
                    child: SizedBox(
                      width: _boldWidth(context, label),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: duration,
                          curve: AppMotion.emphasizedCurve,
                          style: TextStyle(
                            fontFamily: kAppFontFamily,
                            fontSize: 14,
                            fontWeight: i == _chosen
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: i == _chosen
                                ? AppColors.onAccent
                                : palette.textPrimary,
                          ),
                          child: Text(label, maxLines: 1, softWrap: false),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GreenPill extends StatelessWidget {
  const _GreenPill();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.brandGreen,
      borderRadius: BorderRadius.all(Radius.circular(25)),
    ),
  );
}
