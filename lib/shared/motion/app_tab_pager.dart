import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/theme/app_motion.dart';

/// The pages under `AppSegmentedTabs`, as most apps have them (owner,
/// 11 Dec: "how it is supposed to be"): the tabs lie side by side, the one
/// beside the shown one comes with the finger, point for point, and letting
/// go only finishes the slide. Nothing is built at that moment: a tab is
/// built once, ahead of time while the page rests, and kept with its state
/// (its scroll position too). The old way built the new tab when the finger
/// left, in one long frame in which nothing could move.
///
/// [index] is the chosen tab. A swipe that ends on another tab tells
/// [onChanged] once it has arrived; a new [index] from outside (a tap on a
/// tab) slides to it, as its neighbour however far it is. [position] is
/// told where the pages are, in tabs (1.5: half way from the second to the
/// third), for the tabs' pill to follow.
class AppTabPager extends StatefulWidget {
  const AppTabPager({
    super.key,
    required this.index,
    required this.count,
    required this.onChanged,
    required this.builder,
    this.position,
    this.swipe = true,
    this.area,
  });

  final int index;
  final int count;
  final ValueChanged<int> onChanged;

  /// One tab's content. Called again for a tab whenever it is on screen;
  /// a hidden tab keeps what it was last given.
  final Widget Function(BuildContext context, int index) builder;

  final ValueNotifier<double>? position;

  /// False while the page is searching or choosing: no swipe, one tab.
  final bool swipe;

  /// Where the swipe is taken when that is more than the tabs themselves
  /// (the whole page under the header, when the tabs are only a part of a
  /// list): an [AppTabPagerArea] with the same object around that part.
  final AppTabPagerSwipes? area;

  /// How far of the width, or how fast (dp a second), a swipe must go to
  /// change the tab.
  static const far = 0.5;
  static const fast = 450.0;

  /// How long the page rests before the other tabs are built, one by one.
  static const rest = AppMotion.entry;

  @override
  State<AppTabPager> createState() => _AppTabPagerState();
}

class _AppTabPagerState extends State<AppTabPager>
    with SingleTickerProviderStateMixin {
  /// The tab the pages rest on, and the one that shows beside it while a
  /// swipe or a change is under way.
  late int _base = widget.index.clamp(0, widget.count - 1);
  int? _other;

  /// How far the pages have moved, in widths: positive towards the tab on
  /// the right, 1 when [_other] has arrived. Past the first or last tab
  /// nothing comes and the page only gives a little.
  final _offset = ValueNotifier<double>(0);

  late final AnimationController _settle;
  double _from = 0;
  double _to = 0;
  bool _dragging = false;

  /// This swipe began while the last one was still sliding in.
  bool _resumed = false;
  double _width = 400;

  /// The tabs built so far and what each was last given.
  final _built = <int>{};
  final _pages = <int, Widget>{};

  /// A tab keeps its state when it becomes the shown one (in a page that
  /// scrolls, it then takes its place in the layout).
  final _keys = <int, GlobalKey>{};
  Timer? _ahead;

  @override
  void initState() {
    super.initState();
    _settle = AnimationController(vsync: this)..addListener(_settling);
    _built.add(_base);
    widget.area?._pager = this;
    _offset.addListener(_tell);
    _tell();
    _planAhead();
  }

  @override
  void dispose() {
    _ahead?.cancel();
    if (widget.area?._pager == this) widget.area?._pager = null;
    _settle.dispose();
    _offset.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(AppTabPager old) {
    super.didUpdateWidget(old);
    if (widget.area != old.area) {
      if (old.area?._pager == this) old.area?._pager = null;
      widget.area?._pager = this;
    }
    if (widget.count != old.count) {
      _built.removeWhere((i) => i >= widget.count);
      _pages.removeWhere((i, _) => i >= widget.count);
      if (_base >= widget.count || (_other ?? 0) >= widget.count) {
        _settle.stop();
        _base = widget.index.clamp(0, widget.count - 1);
        _other = null;
        _offset.value = 0;
        _built.add(_base);
      }
    }
    // Only a tab chosen from outside moves the pages: the page above
    // builds again for many reasons while a swipe is under way.
    if (widget.index == old.index) return;
    final index = widget.index.clamp(0, widget.count - 1);
    final leaving = _to != 0 && _settle.isAnimating;
    if (index == _base) {
      // Asked back while leaving: return.
      if (leaving) _run(0);
      return;
    }
    // On the way there already.
    if (index == _other && leaving) return;
    if (_dragging) return;
    // Chosen from outside: it comes from its side as the next tab would.
    _settle.stop();
    _offset.value = 0;
    _other = index;
    _built.add(index);
    _run(index > _base ? 1 : -1);
  }

  /// Tells [AppTabPager.position] where the pages are.
  void _tell() {
    final position = widget.position;
    if (position == null) return;
    final other = _other;
    final offset = _offset.value;
    final at = other == null
        ? _base.toDouble()
        : _base + (other - _base) * offset.abs();
    if (position.value == at) return;
    // The tabs listen and are not under this widget: not while it builds.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _tell();
      });
    } else {
      position.value = at;
    }
  }

  void _settling() {
    _offset.value =
        _from + (_to - _from) * AppMotion.enter.transform(_settle.value);
  }

  /// Slides to [to]: 0 back to the shown tab, 1 or -1 on to the other.
  void _run(double to) {
    _from = _offset.value;
    _to = to;
    final distance = (to - _from).abs();
    final duration = AppMotion.of(context, AppMotion.slow) * distance;
    if (duration < AppMotion.quick ~/ 4) {
      _offset.value = to;
      _arrived();
      return;
    }
    _settle
      ..duration = duration
      ..forward(from: 0).whenCompleteOrCancel(() {
        if (mounted && _settle.isCompleted) _arrived();
      });
  }

  void _arrived() {
    if (_dragging) return;
    final other = _other;
    final moved = _to != 0 && other != null;
    setState(() {
      if (moved) _base = other;
      _other = null;
      _to = 0;
      _offset.value = 0;
    });
    _tell();
    if (_base != widget.index) widget.onChanged(_base);
    _planAhead();
  }

  /// Builds the tabs not built yet, the nearest first, one at a time while
  /// nothing moves: a swipe then finds its tab ready.
  void _planAhead() {
    _ahead?.cancel();
    if (!widget.swipe || _built.length >= widget.count) return;
    _ahead = Timer(AppTabPager.rest, () {
      if (!mounted) return;
      if (_dragging || _settle.isAnimating) return;
      final missing = [
        for (var i = 0; i < widget.count; i++)
          if (!_built.contains(i)) i,
      ]..sort((a, b) => (a - _base).abs().compareTo((b - _base).abs()));
      if (missing.isEmpty) return;
      setState(() => _built.add(missing.first));
      _planAhead();
    });
  }

  bool get _swipes => widget.swipe && widget.count > 1;

  void _dragCancel() {
    _dragging = false;
    _run(0);
  }

  void _dragStart(DragStartDetails details) {
    final leaving = _to != 0 && _settle.isAnimating;
    _settle.stop();
    _ahead?.cancel();
    _dragging = true;
    final other = _other;
    _resumed = leaving && other != null;
    if (leaving && other != null) {
      // A new swipe while the last one is still sliding in: that tab is
      // the shown one already, and this swipe goes on from it (owner,
      // 11 Dec: a fast second swipe was lost, it only finished the first).
      setState(() {
        _other = _base;
        _base = other;
        _offset.value -= _to;
        _to = 0;
      });
    }
  }

  void _dragUpdate(DragUpdateDetails details) {
    final next = (_offset.value - details.delta.dx / _width).clamp(-1.0, 1.0);
    final side = next.sign.toInt();
    var other = _other;
    // The tab on the side the finger pulls from; none past the ends.
    if (side != 0 && (other == null || (other - _base).sign != side)) {
      final candidate = _base + side;
      other = candidate >= 0 && candidate < widget.count ? candidate : null;
    }
    if (other != _other || (other != null && !_built.contains(other))) {
      setState(() {
        _other = other;
        if (other != null) _built.add(other);
      });
    }
    _offset.value = next;
  }

  void _dragEnd(DragEndDetails details) {
    _dragging = false;
    final offset = _offset.value;
    final v = details.primaryVelocity ?? 0;
    if (v.abs() > AppTabPager.fast) {
      // A flick goes one tab the way it points, wherever the pages are.
      final way = -v.sign.toInt();
      if (offset.sign == way && _other != null) {
        _run(way.toDouble());
        return;
      }
      if (offset.sign == -way && !_resumed) {
        // It points back at the shown tab.
        _run(0);
        return;
      }
      // (After a swipe that was still sliding in, what is left on that
      // side is the tab before: the flick goes on to the next one.)
      final target = _base + way;
      if (target < 0 || target >= widget.count) {
        _run(0);
        return;
      }
      setState(() {
        _other = target;
        _built.add(target);
      });
      _run(way.toDouble());
      return;
    }
    final go = _other != null && offset.abs() > AppTabPager.far;
    _run(go ? offset.sign : 0);
  }

  /// Where tab [i] stands, in dp from its place; null when it is hidden.
  double? _dx(int i, double offset) {
    if (i == _base) {
      // Past the ends the page gives a little and nothing comes.
      return _other == null ? -offset * _width * 0.3 : -offset * _width;
    }
    if (i == _other && offset != 0) return (offset.sign - offset) * _width;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final shown = <int>{_base, ?_other};
    for (final i in _built) {
      // A hidden tab keeps the widget it had: it is not built again until
      // it shows.
      if (shown.contains(i) || !_pages.containsKey(i)) {
        _pages[i] = widget.builder(context, i);
      }
    }
    final order = _built.toList()..sort();
    final pages = LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.hasBoundedWidth) _width = constraints.maxWidth;
        final bounded = constraints.hasBoundedHeight;
        return Stack(
          fit: StackFit.passthrough,
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            for (final i in order)
              // In a page of fixed height all tabs take its room; in one
              // that scrolls, the shown tab gives the height and the
              // others float.
              bounded || i == _base
                  ? _Slot(
                      key: ValueKey(i),
                      offset: _offset,
                      dx: (offset) => _dx(i, offset),
                      child: KeyedSubtree(
                        key: _keys.putIfAbsent(i, GlobalKey.new),
                        child: _pages[i]!,
                      ),
                    )
                  : Positioned(
                      key: ValueKey(i),
                      top: 0,
                      left: 0,
                      right: 0,
                      child: _Slot(
                        offset: _offset,
                        dx: (offset) => _dx(i, offset),
                        child: KeyedSubtree(
                          key: _keys.putIfAbsent(i, GlobalKey.new),
                          child: _pages[i]!,
                        ),
                      ),
                    ),
          ],
        );
      },
    );
    if (!_swipes || widget.area != null) return pages;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragStart: _dragStart,
      onHorizontalDragUpdate: _dragUpdate,
      onHorizontalDragEnd: _dragEnd,
      onHorizontalDragCancel: _dragCancel,
      child: pages,
    );
  }
}

/// Ties an [AppTabPagerArea] to the [AppTabPager] it swipes.
class AppTabPagerSwipes {
  _AppTabPagerState? _pager;
}

/// Takes the sideways swipes of all of [child] for the [AppTabPager] that
/// has the same [swipes] (a page whose tabs are only a part of its list).
class AppTabPagerArea extends StatelessWidget {
  const AppTabPagerArea({super.key, required this.swipes, required this.child});

  final AppTabPagerSwipes swipes;
  final Widget child;

  _AppTabPagerState? get _pager {
    final pager = swipes._pager;
    return pager != null && pager.mounted && pager._swipes ? pager : null;
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onHorizontalDragStart: (d) => _pager?._dragStart(d),
    onHorizontalDragUpdate: (d) => _pager?._dragUpdate(d),
    onHorizontalDragEnd: (d) => _pager?._dragEnd(d),
    onHorizontalDragCancel: () => _pager?._dragCancel(),
    child: child,
  );
}

/// One tab in its place: moved sideways without being drawn again (its own
/// layer), and not drawn while it is hidden.
class _Slot extends StatelessWidget {
  const _Slot({
    super.key,
    required this.offset,
    required this.dx,
    required this.child,
  });

  final ValueListenable<double> offset;
  final double? Function(double offset) dx;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: offset,
    child: RepaintBoundary(child: child),
    builder: (context, offset, child) {
      final at = dx(offset);
      // Hidden, not paused: what comes in by itself (a photo that fades
      // in, rows that rise) has done so by the time the tab shows.
      return Offstage(
        offstage: at == null,
        child: Transform.translate(offset: Offset(at ?? 0, 0), child: child),
      );
    },
  );
}
