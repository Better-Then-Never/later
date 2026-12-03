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
    required this.extent,
    required this.onHeight,
    this.leadingSlot = 0,
    this.trailingRoom = 150,
    this.onStripTap,
  });

  /// The strip's height under the status bar.
  static const stripHeight = 80.0;

  /// The stamp's size in the strip.
  static const stripStamp = 56.0;

  /// 0: the whole postcard; 1: the strip. Follows the scroll exactly.
  final double collapse;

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

/// The postcard laid out for [PostcardMorph.collapse]: every part travels
/// from its place on the card to its place in the strip. The card shrinks
/// with the scroll; the photo grows to the screen's edges; the stamp flies
/// along a curve into the strip's corner, turning; the name and username
/// slide over, shrink and turn white as they reach the photo; the words
/// below (About me, the numbers) fade first.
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
  final Widget about;
  final Widget counts;
  final String stripName;
  final String stripUsername;
  final VoidCallback? onCoverTap;

  static double _clamp(double x) => x.clamp(0.0, 1.0);
  static double _seg(double p, double a, double b) => _clamp((p - a) / (b - a));

  /// Ease in and out (cubic): slow away, quick through the middle, settled.
  static double _eio(double t) =>
      t < 0.5 ? 4 * t * t * t : 1 - math.pow(-2 * t + 2, 3) / 2;
  static double _eo(double t) => 1 - math.pow(1 - t, 3).toDouble();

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
    const stamp = ProfilePostcard.stampSize;
    final slot = morph.leadingSlot;

    // The card: from inset and rounded to the strip, its bottom with the
    // page (the header's height).
    final cardL = 8 * (1 - p);
    final cardT = (top + 8) * (1 - p);
    final card = Rect.fromLTRB(cardL, cardT, width - cardL, morph.extent);
    final cardRadius = BorderRadius.vertical(
      top: Radius.circular(20 * (1 - p)),
      bottom: Radius.circular(lerpDouble(20, 24, p)!),
    );

    // The photo grows to the edges and the strip's height.
    final ec = _eio(p);
    final cover = Rect.lerp(
      Rect.fromLTWH(16, top + 16, width - 32, photo),
      Rect.fromLTWH(0, 0, width, top + PostcardMorph.stripHeight),
      ec,
    )!;

    // The stamp flies along a curve, with a little swing on the way.
    final es = _eio(_seg(p, 0.05, 1));
    final from = Offset(width - 24 - stamp / 2, top + 16 + photo);
    final to = Offset(
      16 + slot + PostcardMorph.stripStamp / 2,
      top + 10 + (PostcardMorph.stripHeight - 22) / 2,
    );
    final via = Offset(
      to.dx + 0.8 * (from.dx - to.dx),
      to.dy + 0.08 * (from.dy - to.dy),
    );
    Offset bezier(double t) =>
        from * ((1 - t) * (1 - t)) + via * (2 * (1 - t) * t) + to * (t * t);
    final centre = bezier(es);
    final turn =
        ((-4 - stampTilt) * es + 7 * math.sin(math.pi * es)) * math.pi / 180;
    final stampScale = lerpDouble(1, PostcardMorph.stripStamp / stamp, es)!;

    // The name and username: the card's words move and shrink into the
    // strip's, crossing over to them on the way.
    final big = Offset(26, top + 16 + photo + 14);
    final smallLeft = 16 + slot + PostcardMorph.stripStamp + 12;
    final small = Offset(smallLeft, top + 19);
    final en = _eio(_seg(p, 0.15, 1));
    final anchor = Offset.lerp(big, small, en)!;
    final cross = _eio(_seg(p, 0.25, 0.55));
    const ratio = 19 / 26;

    // The words below go first.
    final fade = _eo(_seg(p, 0, 0.3));
    final lift = -14 * _eo(_seg(p, 0, 0.35));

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
              ignoring: p > 0.05,
              child: Transform.translate(
                offset: Offset(0, lift),
                child: Opacity(
                  opacity: 1 - fade,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 18),
                      about,
                      const SizedBox(height: 12),
                      Divider(height: 1, thickness: 1, color: palette.divider),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                        child: counts,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return SizedBox(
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
                    blurRadius: lerpDouble(24, 14, p)!,
                    offset: Offset(0, lerpDouble(8, 4, p)!),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: cardRadius,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // The card's words stay where they are on the page;
                    // the shrinking card cuts them off.
                    Positioned(
                      left: -cardL,
                      top: top + 8 - cardT,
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
              onTap: p < 0.05 ? onCoverTap : null,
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
                        opacity: _eio(_seg(p, 0.1, 0.55)),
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
          if (p > 0 && cross < 1)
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
                child: SizedBox.square(dimension: stamp, child: this.stamp),
              ),
            ),
          ),
        ],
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
