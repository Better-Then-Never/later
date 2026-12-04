import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import 'profile_postcard.dart';

/// Where a [PostcardScaffold]'s header is between the whole postcard and
/// the photo strip it becomes (the "shared morph", owner 6 Nov: version 1
/// of the animation prototypes).
class PostcardMorph {
  const PostcardMorph({
    required this.collapse,
    required this.shrink,
    required this.range,
    required this.extent,
    required this.onHeight,
    this.leadingSlot = 0,
    this.trailingRoom = 150,
    this.onStripTap,
  });

  /// The strip's height under the status bar.
  static const stripHeight = 80.0;

  /// The buttons' inset from the top and the side: inside the photo's
  /// corner on the card (owner, 3 Dec: room around them), at the strip's
  /// edge once it is the strip.
  static double buttonInset(double shrink) => lerpDouble(
    24,
    14,
    Curves.easeInOut.transform((shrink / 120).clamp(0.0, 1.0)),
  )!;

  /// The buttons' top under the status bar.
  static double buttonTop(double shrink) => lerpDouble(
    24,
    20,
    Curves.easeInOut.transform((shrink / 120).clamp(0.0, 1.0)),
  )!;

  /// The stamp's size in the strip.
  static const stripStamp = 56.0;

  /// 0: the whole postcard; 1: the strip. Follows the scroll exactly.
  final double collapse;

  /// How far the page has scrolled into the postcard (dp, up to the
  /// difference between the card and the strip).
  final double shrink;

  /// How far the page scrolls before the postcard is the strip.
  final double range;

  /// The header's height now (status bar included).
  final double extent;

  /// The header's whole height (status bar, margin and the card), measured
  /// from the laid out card: the scaffold scrolls the difference away.
  final ValueChanged<double> onHeight;

  /// Room in the strip for a button on the left (a friend's Back).
  final double leadingSlot;

  /// Room the buttons on the right take in the strip: the name and the
  /// username stop before it.
  final double trailingRoom;

  /// A tap on the strip (back to the top).
  final VoidCallback? onStripTap;
}

/// The postcard laid out for [PostcardMorph.shrink]: everything on the card
/// moves with the page, as if it were simply scrolling, and docks in the
/// strip when it gets there (owner, 3 Dec: no white left waiting). The photo
/// rides up and widens to the screen's edges as it becomes the strip; the
/// name and username slide into the strip, shrink and turn white as they
/// reach the photo; the words below go under the strip with the page; the
/// stamp lifts off first and flies into the strip's corner, turning.
class MorphingPostcard extends StatelessWidget {
  const MorphingPostcard({
    super.key,
    required this.morph,
    required this.photoHeight,
    required this.cover,
    required this.stamp,
    required this.stampTilt,
    required this.name,
    required this.subtitle,
    required this.about,
    required this.counts,
    required this.stripName,
    required this.stripUsername,
    this.onCoverTap,
  });

  final PostcardMorph morph;
  final double photoHeight;
  final Widget cover;

  /// At [ProfilePostcard.stampSize]; scaled down for the strip.
  final Widget stamp;

  /// The stamp's own tilt on the card (degrees); it ends at -4 in the strip.
  final double stampTilt;
  final Widget name;
  final Widget subtitle;

  /// Null when there is none: its room goes too (owner, 3 Dec: an empty
  /// About me left a white gap on a friend's postcard).
  final Widget? about;
  final Widget counts;
  final String stripName;
  final String stripUsername;
  final VoidCallback? onCoverTap;

  static double _clamp(double x) => x.clamp(0.0, 1.0);

  /// Ease in and out (cubic): slow away, quick through the middle, settled.
  static double _eio(double t) =>
      t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;

  @override
  Widget build(BuildContext context) {
    // The pulled-open photo grows as before (350 ms, emphasized).
    return TweenAnimationBuilder<double>(
      tween: Tween(end: photoHeight),
      duration: AppMotion.of(context, AppMotion.reveal),
      curve: AppMotion.emphasizedCurve,
      builder: (context, photo, _) => LayoutBuilder(
        builder: (context, box) => _layout(context, box.maxWidth, photo),
      ),
    );
  }

  Widget _layout(BuildContext context, double width, double photo) {
    final palette = context.palette;
    final top = MediaQuery.paddingOf(context).top;
    final p = _clamp(morph.collapse);
    final s = math.max(0.0, morph.shrink);
    const stamp = ProfilePostcard.stampSize;
    const strip = PostcardMorph.stripHeight;
    final slot = morph.leadingSlot;

    // The photo: its top goes up with the page until the screen's top, its
    // bottom until the strip's; meanwhile it widens to the edges.
    final docked = photo + 16 - strip;
    final tc = _clamp(s / docked);
    final ec = _eio(tc);
    final cover = Rect.fromLTRB(
      16 * (1 - ec),
      math.max(0, top + 16 - s),
      width - 16 * (1 - ec),
      math.max(top + strip, top + 16 + photo - s),
    );

    // The card around it, its bottom with the page (the header's height).
    final cardL = 8 * (1 - ec);
    final cardT = math.max(0.0, top + 8 - s);
    final card = Rect.fromLTRB(cardL, cardT, width - cardL, morph.extent);
    final cardRadius = BorderRadius.vertical(
      top: Radius.circular(20 * (1 - tc)),
      bottom: Radius.circular(lerpDouble(20, 24, ec)!),
    );

    // The stamp flies into the strip's corner over the whole fold, landing
    // as the strip forms (owner, 3 Dec: over the first 150 dp it was too
    // fast), turning, with a little swing on the way.
    final from = Offset(width - 24 - stamp / 2, top + 16 + photo);
    final to = Offset(
      16 + slot + PostcardMorph.stripStamp / 2,
      top + 14 + (strip - 22) / 2,
    );
    final ts = _clamp(s / morph.range);
    final rise = _eio(ts);
    final slide = _eio(ts);
    final centre = Offset(
      lerpDouble(from.dx, to.dx, slide)!,
      lerpDouble(from.dy, to.dy, rise)!,
    );
    final turn =
        ((-4 - stampTilt) * slide + 7 * math.sin(math.pi * ts)) * math.pi / 180;
    final stampScale = lerpDouble(1, PostcardMorph.stripStamp / stamp, slide)!;

    // The name and username go up with the page, slide over and shrink,
    // and dock in the strip; they turn white as they reach the photo.
    final big = Offset(26, top + 16 + photo + 14);
    final smallLeft = 16 + slot + PostcardMorph.stripStamp + 12;
    final small = Offset(smallLeft, top + 19);
    final tn = _clamp(s / math.min(big.dy - small.dy, morph.range));
    final en = _eio(tn);
    final anchor = Offset(
      lerpDouble(big.dx, small.dx, en)!,
      lerpDouble(big.dy, small.dy, tn)!,
    );
    // From a little before the name meets the strip's edge.
    final reach = big.dy - (top + strip) - 10;
    final cross = _eio(_clamp((s - reach) / 50));
    const ratio = 19 / 26;

    final natural = ReportSize(
      onSize: (size) => morph.onHeight(top + 8 + size.height),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: photo),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, stamp + 20, 0),
              // Here at rest; once moving, its travelling copy draws it.
              child: Opacity(
                opacity: p == 0 ? 1 : 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [name, const SizedBox(height: 4), subtitle],
                ),
              ),
            ),
            IgnorePointer(
              ignoring: s > 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (about case final about?) ...[
                    const SizedBox(height: 18),
                    about,
                  ],
                  const SizedBox(height: 12),
                  Divider(height: 1, thickness: 1, color: palette.divider),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                    child: counts,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return PostcardFold(
      fold: p,
      child: SizedBox(
        height: morph.extent,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fromRect(
              rect: card,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: cardRadius,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.passportShadow,
                      blurRadius: lerpDouble(24, 14, ec)!,
                      offset: Offset(0, lerpDouble(8, 4, ec)!),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: cardRadius,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // The card's words go up with the page and under the
                      // strip.
                      Positioned(
                        left: -cardL,
                        top: top + 8 - s - cardT,
                        width: width,
                        child: natural,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fromRect(
              rect: cover,
              child: GestureDetector(
                onTap: s < 2 ? onCoverTap : null,
                child: ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(14 * (1 - ec)),
                    bottom: Radius.circular(lerpDouble(14, 24, ec)!),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      this.cover,
                      // Keeps the white buttons readable on bright skies.
                      const Align(
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          height: 96,
                          width: double.infinity,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  AppColors.mediaShade,
                                  Colors.transparent,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      IgnorePointer(
                        child: Opacity(
                          opacity: _eio(_clamp((s - 40) / (docked + 20))),
                          child: const ColoredBox(color: AppColors.mediaScrim),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Collapsed, the strip takes a tap (back to the top) instead of
            // the cover's own (change the photo).
            if (p > 0.95 && morph.onStripTap != null)
              Positioned.fromRect(
                rect: cover,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: morph.onStripTap,
                ),
              ),
            if (s > 0 && cross < 1)
              Positioned(
                left: anchor.dx,
                top: anchor.dy,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 1 - cross,
                    child: Transform.scale(
                      scale: lerpDouble(1, ratio, en)!,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: width - 178,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [name, const SizedBox(height: 4), subtitle],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            if (cross > 0)
              Positioned(
                left: anchor.dx,
                top: anchor.dy,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: cross,
                    child: Transform.scale(
                      scale: lerpDouble(1 / ratio, 1, en)!,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: math.max(
                          0,
                          width - smallLeft - morph.trailingRoom,
                        ),
                        child: _StripWords(
                          name: stripName,
                          username: stripUsername,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              left: centre.dx - stamp / 2,
              top: centre.dy - stamp / 2,
              child: Transform.rotate(
                angle: turn,
                child: Transform.scale(
                  scale: stampScale,
                  // A polaroid is taller than wide: it rises above the square
                  // (its bottom stays, as on the still card).
                  child: SizedBox.square(
                    dimension: stamp,
                    child: OverflowBox(
                      maxHeight: double.infinity,
                      alignment: Alignment.bottomCenter,
                      child: this.stamp,
                    ),
                  ),
                ),
              ),
            ),
            // Collapsed, a tap on the picture opens the postcard again
            // (owner, 4 Dec) instead of changing the photo.
            if (p > 0.95 && morph.onStripTap != null)
              Positioned.fromRect(
                rect: Rect.fromCenter(
                  center: centre,
                  width: math.max(48, stamp * stampScale),
                  height: math.max(48, stamp * stampScale),
                ),
                child: Semantics(
                  button: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: morph.onStripTap,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The name and username in the strip: white on the dimmed photo.
class _StripWords extends StatelessWidget {
  const _StripWords({required this.name, required this.username});

  final String name;
  final String username;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.body.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: AppColors.onMedia,
        ),
      ),
      if (username.isNotEmpty)
        Text(
          '@$username',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            color: AppColors.onMediaMuted,
          ),
        ),
    ],
  );
}

/// Tells [onSize] its child's size after each layout that changed it (the
/// card's height for the header's scroll range, the buttons' width).
class ReportSize extends SingleChildRenderObjectWidget {
  const ReportSize({super.key, required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderReportSize(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderReportSize renderObject,
  ) => renderObject.onSize = onSize;
}

class RenderReportSize extends RenderProxyBox {
  RenderReportSize(this.onSize);

  ValueChanged<Size> onSize;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _last) return;
    _last = size;
    final reported = size;
    // Not during layout: the scaffold rebuilds with the new range.
    SchedulerBinding.instance.addPostFrameCallback((_) => onSize(reported));
  }
}

/// How far the postcard has turned into the strip (0 the whole card, 1 the
/// strip), for what sits on its cover and its stamp: the invitations to
/// add a photo ("Add a cover photo", the camera on an empty stamp) belong
/// to the open card and fade away as it folds (owner, 4 Dec).
class PostcardFold extends InheritedWidget {
  const PostcardFold({super.key, required this.fold, required super.child});

  final double fold;

  /// 1 on the open card, 0 from a third of the way to the strip on; 1
  /// where there is no folding postcard above.
  static double invitation(BuildContext context) {
    final fold =
        context.dependOnInheritedWidgetOfExactType<PostcardFold>()?.fold ?? 0;
    return (1 - fold * 3).clamp(0.0, 1.0);
  }

  @override
  bool updateShouldNotify(PostcardFold oldWidget) => oldWidget.fold != fold;
}
