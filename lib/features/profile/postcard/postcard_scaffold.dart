import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import 'postcard_morph.dart';
import 'postcard_scroll.dart';

/// A page that starts with a postcard (Profile v4): yours or a friend's.
///
/// The postcard is the page's header: as the page scrolls it turns into the
/// photo strip, following the finger (see [MorphingPostcard]), and it never
/// rests half way: let go in between and it settles on the nearer end. It
/// opens to the whole photo when pulled down at the top and stays open;
/// scrolling closes it. [buttons] sit top right and [leading] top left in
/// every state.
class PostcardScaffold extends StatefulWidget {
  const PostcardScaffold({
    super.key,
    required this.postcard,
    required this.buttons,
    required this.body,
    this.leading,
    this.bottomPadding = 24,
  });

  /// Builds the postcard; `open` is true while pulled open, `morph` says
  /// how far it has turned into the strip.
  final Widget Function(BuildContext context, bool open, PostcardMorph morph)
  postcard;
  final Widget buttons;
  final Widget? leading;
  final List<Widget> body;
  final double bottomPadding;

  @override
  State<PostcardScaffold> createState() => _PostcardScaffoldState();
}

class _PostcardScaffoldState extends State<PostcardScaffold> {
  final _postcard = PostcardScroll();
  final _scroll = ScrollController();
  bool _wasOpen = false;

  /// The header's whole height, once the card has been laid out.
  double? _height;

  /// Until then: about a card with a two-line About me.
  static const _guess = 420.0;

  /// The buttons' width, once laid out: the strip's words stop before them.
  double _buttons = 136;

  @override
  void initState() {
    super.initState();
    _postcard.addListener(_changed);
  }

  void _changed() {
    if (_postcard.open && !_wasOpen) HapticFeedback.lightImpact();
    _wasOpen = _postcard.open;
    setState(() {});
  }

  void _measured(double height) {
    if (!mounted || (_height != null && (height - _height!).abs() < 0.5)) {
      return;
    }
    setState(() => _height = height);
    // A card that grew or shrank under a resting page (the photo closing).
    _settleSoon();
  }

  void _buttonsMeasured(Size size) {
    if (!mounted || (size.width - _buttons).abs() < 0.5) return;
    setState(() => _buttons = size.width);
  }

  @override
  void dispose() {
    _postcard.removeListener(_changed);
    _postcard.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Fingers on the page: it never settles under one.
  final _fingers = <int>{};

  /// How far the page scrolls before the postcard is the strip.
  double _range = 0;

  /// Whether a settle is already waiting for the next frame.
  bool _settleQueued = false;

  /// After the page stops, the last finger lifts, or the card changes
  /// height: if the postcard rests between the card and the strip, on to
  /// the nearer end. A finger that stops a fling (or a settle) and lifts
  /// without dragging ends no scroll, so the lift is checked too (owner,
  /// 3 Dec: it stayed half folded).
  void _settleSoon() {
    if (_settleQueued) return;
    _settleQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _settleQueued = false;
      if (!mounted || !_scroll.hasClients || _fingers.isNotEmpty) return;
      final position = _scroll.position;
      // Still moving (a fling): its end checks again.
      if (position.isScrollingNotifier.value) return;
      final pixels = position.pixels;
      if (pixels <= 0.5 || pixels >= _range - 0.5) return;
      // Never past the page's end: a target it cannot reach would end
      // short of it and settle again, every frame.
      final target = math.min(
        pixels < _range / 2 ? 0.0 : _range,
        position.maxScrollExtent,
      );
      if ((target - pixels).abs() < 0.5) return;
      _scroll.animateTo(
        target,
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.emphasizedCurve,
      );
    });
    // A page that has just stopped draws no more frames by itself: without
    // asking for one the check waited for the next touch (owner, 3 Dec).
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _lifted(PointerEvent event) {
    _fingers.remove(event.pointer);
    if (_fingers.isEmpty) _settleSoon();
  }

  void _toTop() => _scroll.animateTo(
    0,
    duration: AppMotion.of(context, AppMotion.reveal),
    curve: AppMotion.emphasizedCurve,
  );

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final min = top + PostcardMorph.stripHeight;
    final max = math.max(min + 1, _height ?? top + 8 + _guess);
    _range = max - min;
    final slot = widget.leading == null ? 0.0 : 50.0;
    // The postcard for how far the page has scrolled into it (dp) and its
    // height now.
    Widget header(double shrink, double extent) {
      final range = max - min;
      final inset = PostcardMorph.buttonInset(shrink);
      final buttonsTop = top + PostcardMorph.buttonTop(shrink);
      return Stack(
        children: [
          Positioned.fill(
            child: widget.postcard(
              context,
              _postcard.open,
              PostcardMorph(
                collapse: range <= 0 ? 1.0 : (shrink / range).clamp(0.0, 1.0),
                shrink: math.min(shrink, range),
                range: range,
                extent: extent,
                onHeight: _measured,
                leadingSlot: slot,
                trailingRoom: 14 + _buttons + 8,
                onStripTap: _toTop,
              ),
            ),
          ),
          // The buttons ride in the photo's corner.
          if (widget.leading != null)
            Positioned(top: buttonsTop, left: inset, child: widget.leading!),
          Positioned(
            top: buttonsTop,
            right: inset,
            child: ReportSize(onSize: _buttonsMeasured, child: widget.buttons),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: context.palette.background,
      body: Listener(
        onPointerDown: (event) => _fingers.add(event.pointer),
        onPointerUp: _lifted,
        onPointerCancel: _lifted,
        child: Stack(
          children: [
            NotificationListener<ScrollNotification>(
              onNotification: (n) {
                _postcard.onScroll(n);
                if (n is ScrollEndNotification && n.depth == 0) {
                  _settleSoon();
                }
                return false;
              },
              child: CustomScrollView(
                controller: _scroll,
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  // The postcard's room; the postcard itself is drawn
                  // above the page (below), so the page's overscroll
                  // stretch never stretches it (owner, 3 Dec).
                  SliverToBoxAdapter(child: SizedBox(height: max)),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      8,
                      16,
                      widget.bottomPadding,
                    ),
                    sliver: SliverList.list(children: widget.body),
                  ),
                  // A short page (a friend with little on it) still scrolls
                  // far enough for the postcard to become the strip.
                  SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final short =
                          constraints.viewportMainAxisExtent +
                          (max - min) -
                          constraints.precedingScrollExtent;
                      return SliverToBoxAdapter(
                        child: SizedBox(height: math.max(0, short)),
                      );
                    },
                  ),
                ],
              ),
            ),
            // The postcard: the whole card at rest, the strip once the page
            // has scrolled by the difference; pinned on top.
            AnimatedBuilder(
              animation: _scroll,
              builder: (context, _) {
                // The newest position (a rebuild can briefly attach two).
                final pixels = _scroll.positions.isEmpty
                    ? 0.0
                    : _scroll.positions.last.pixels;
                final shrink = math.max(0.0, pixels);
                final extent = (max - shrink).clamp(min, max);
                return Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: extent,
                  child: _DragThrough(
                    controller: _scroll,
                    child: header(shrink, extent),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Drags that start on the postcard scroll the page under it, as when the
/// postcard was part of the page.
class _DragThrough extends StatefulWidget {
  const _DragThrough({required this.controller, required this.child});

  final ScrollController controller;
  final Widget child;

  @override
  State<_DragThrough> createState() => _DragThroughState();
}

class _DragThroughState extends State<_DragThrough> {
  ScrollHoldController? _hold;
  Drag? _drag;

  ScrollPosition? get _position => widget.controller.positions.isEmpty
      ? null
      : widget.controller.positions.last;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onVerticalDragDown: (_) => _hold = _position?.hold(() => _hold = null),
    onVerticalDragStart: (details) =>
        _drag = _position?.drag(details, () => _drag = null),
    onVerticalDragUpdate: (details) => _drag?.update(details),
    onVerticalDragEnd: (details) => _drag?.end(details),
    onVerticalDragCancel: () {
      _hold?.cancel();
      _drag?.cancel();
    },
    child: widget.child,
  );
}
