import 'dart:math' as math;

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
  }

  @override
  void dispose() {
    _postcard.removeListener(_changed);
    _postcard.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Let go between the postcard and the strip: on to the nearer end.
  void _settle(double pixels, double range) {
    if (pixels <= 0.5 || pixels >= range - 0.5) return;
    final target = pixels < range / 2 ? 0.0 : range;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.animateTo(
        target,
        duration: AppMotion.of(context, AppMotion.slow),
        curve: AppMotion.emphasizedCurve,
      );
    });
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
    final slot = widget.leading == null ? 0.0 : 50.0;
    return Scaffold(
      backgroundColor: context.palette.background,
      body: Stack(
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (n) {
              _postcard.onScroll(n);
              if (n is ScrollEndNotification && n.depth == 0) {
                _settle(n.metrics.pixels, max - min);
              }
              return false;
            },
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PostcardHeader(
                    min: min,
                    max: max,
                    builder: (context, collapse, extent) => widget.postcard(
                      context,
                      _postcard.open,
                      PostcardMorph(
                        collapse: collapse,
                        extent: extent,
                        onHeight: _measured,
                        leadingSlot: slot,
                        onStripTap: _toTop,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 8, 16, widget.bottomPadding),
                  sliver: SliverList.list(children: widget.body),
                ),
              ],
            ),
          ),
          if (widget.leading != null)
            Positioned(top: top + 14, left: 14, child: widget.leading!),
          Positioned(top: top + 14, right: 14, child: widget.buttons),
        ],
      ),
    );
  }
}

/// The pinned header: the whole postcard at rest, the strip once scrolled
/// by the difference.
class _PostcardHeader extends SliverPersistentHeaderDelegate {
  _PostcardHeader({
    required this.min,
    required this.max,
    required this.builder,
  });

  final double min;
  final double max;
  final Widget Function(BuildContext context, double collapse, double extent)
  builder;

  @override
  double get minExtent => min;

  @override
  double get maxExtent => max;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final range = max - min;
    final collapse = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final extent = (max - shrinkOffset).clamp(min, max);
    return builder(context, collapse, extent);
  }

  // The builder reads the page's state: always build again.
  @override
  bool shouldRebuild(_PostcardHeader oldDelegate) => true;
}
