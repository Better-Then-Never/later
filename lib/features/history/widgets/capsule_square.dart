import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/capsule.dart';
import '../../../data/services/app_image_cache.dart';
import '../../../shared/loading/later_loading.dart';
import '../../../shared/widgets/capsule/cropped_photo.dart';
import '../../capsules/opening/capsule_wrap.dart';
import '../../map/widgets/capsule_info_panel.dart';
import '../history_index.dart';

/// A capsule's square in "My capsules" (Figma page 22, "Every row kind"):
/// its photo as the author's square when it is open; wrapped in its colour
/// with the seal and the ring of time passed while it waits for a day; a
/// piece of map with a radar while it waits to be opened at its place; the
/// wrapping with a small map on it for both. A waiting capsule never shows
/// its photo.
class CapsuleSquare extends StatelessWidget {
  const CapsuleSquare({
    super.key,
    required this.capsule,
    required this.standing,
    required this.now,
    this.size = 68,
    this.radius = 12,
    this.ringProgress,
  });

  /// As it should be shown (a sealed one resolved by CapsuleLocks).
  final Capsule capsule;
  final CapsuleStanding standing;
  final DateTime now;
  final double size;
  final double radius;

  /// Fills the ring instead of the time passed (a hold in progress).
  final double? ringProgress;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SizedBox.square(
      dimension: size,
      child: switch (standing) {
        CapsuleStanding.open => _photo(context),
        CapsuleStanding.uploading => _uploading(context),
        CapsuleStanding.waitsThere => MapPiece(
          color: capsule.color,
          size: size,
        ),
        CapsuleStanding.waitsDay ||
        CapsuleStanding.yours => _wrapped(context, place: false),
        CapsuleStanding.waitsDayThere => _wrapped(context, place: true),
      },
    ),
  );

  Widget _photo(BuildContext context) {
    final thumb = capsule.thumbUrl;
    final url = thumb ?? capsule.imageUrl;
    if (url == null || url.isEmpty) return _empty(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        // A thumbnail is the author's square already; the whole photo is
        // cut to it here.
        if (thumb != null && thumb.isNotEmpty)
          _image(context, url, BoxFit.cover)
        else
          CroppedPhoto(
            crop: capsule.crop,
            image: (fit) => _image(context, url, fit),
          ),
        if (capsule.isLoop)
          Positioned(
            left: size * 4 / 68,
            top: size * 4 / 68,
            child: const _LoopBadge(),
          ),
      ],
    );
  }

  Widget _uploading(BuildContext context) {
    final palette = context.palette;
    return Stack(
      fit: StackFit.expand,
      children: [
        _photo(context),
        ColoredBox(color: palette.surface.withValues(alpha: 0.55)),
        Center(
          child: Image.asset(
            AppIcons.friendsPending,
            width: size * 24 / 68,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }

  Widget _empty(BuildContext context) =>
      ColoredBox(color: context.palette.skeleton);

  Widget _image(BuildContext context, String url, BoxFit fit) {
    final width = AppImageCache.decodeWidth(
      size,
      MediaQuery.devicePixelRatioOf(context),
    );
    // A capsule in the outbox shows its photo from the phone.
    if (url.startsWith('file:')) {
      return Image.file(
        File.fromUri(Uri.parse(url)),
        fit: fit,
        cacheWidth: width,
        errorBuilder: (context, _, _) => _empty(context),
      );
    }
    return LaterPhoto(
      image: AppImageCache.provider(url, width: width),
      fit: fit,
    );
  }

  Widget _wrapped(BuildContext context, {required bool place}) {
    final palette = context.palette;
    final ring = size * 46 / 68;
    // Small and off the corner (owner, 12 Dec).
    final badge = size * 20 / 68;
    return Stack(
      fit: StackFit.expand,
      children: [
        CapsuleWrapPattern(
          cover: CapsuleWrap.coverOf(capsule.color, dark: palette.isDark),
          pin: AppIcons.mapPin(capsule.color.name),
          dark: palette.isDark,
          cell: size * 26 / 68,
        ),
        Center(
          child: SizedBox.square(
            dimension: ring,
            child: CustomPaint(
              painter: _RingPainter(
                progress:
                    ringProgress ??
                    (standing == CapsuleStanding.yours
                        ? 1
                        : CapsuleInfoPanel.waitDone(capsule, now)),
                track: palette.surface.withValues(alpha: 0.6),
                fill: AppColors.brandGreen,
                seal: palette.surface,
              ),
              child: Center(
                child: Image.asset(
                  AppIcons.mapPin(capsule.color.name),
                  width: size * 22 / 68,
                  height: size * 22 / 68,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
        if (place)
          Positioned(
            right: size * 5 / 68,
            bottom: size * 5 / 68,
            child: Container(
              width: badge,
              height: badge,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: palette.surface,
                  width: 2,
                  strokeAlign: BorderSide.strokeAlignOutside,
                ),
              ),
              child: ClipOval(
                child: MapPiece(color: capsule.color, size: badge, spot: true),
              ),
            ),
          ),
      ],
    );
  }
}

/// "Loop" on a loop capsule's square.
class _LoopBadge extends StatelessWidget {
  const _LoopBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.mediaScrim,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      context.l10n.capsulesLoopMark,
      textScaler: TextScaler.noScaling,
      style: AppTextStyles.body.copyWith(
        fontSize: 10,
        height: 1.1,
        fontWeight: FontWeight.bold,
        color: AppColors.onMedia,
      ),
    ),
  );
}

/// The seal of a wrapped square: a pale track, the green arc of the time
/// that has passed (from the top, clockwise) and the white disc inside.
class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.track,
    required this.fill,
    required this.seal,
  });

  final double progress;
  final Color track;
  final Color fill;
  final Color seal;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    // 46 dp ring around a 38 dp seal: a 4 dp band.
    final band = size.width * 4 / 46;
    final rect = Rect.fromCircle(
      center: centre,
      radius: size.width / 2 - band / 2,
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = band
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, stroke..color = track);
    if (progress > 0) {
      canvas.drawArc(
        rect,
        -math.pi / 2,
        math.pi * 2 * progress.clamp(0.0, 1.0),
        false,
        stroke..color = fill,
      );
    }
    canvas.drawCircle(centre, size.width / 2 - band, Paint()..color = seal);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress ||
      old.track != track ||
      old.fill != fill ||
      old.seal != seal;
}

/// A drawn piece of map with the capsule's pin and a radar around it: a
/// capsule that opens only at its place. Not the real map: a waiting
/// capsule does not show where it is more exactly than its row says.
/// [spot]: the small one on a wrapped square, a green dot instead of the
/// pin and no radar.
class MapPiece extends StatelessWidget {
  const MapPiece({
    super.key,
    required this.color,
    required this.size,
    this.spot = false,
  });

  final CapsuleColor color;
  final double size;
  final bool spot;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _MapPainter(
              ground: palette.isDark
                  ? AppColors.mapGroundDark
                  : AppColors.mapGroundLight,
              park: _tone(AppColors.artPark, palette),
              water: _tone(AppColors.artWater, palette),
              road: palette.isDark ? palette.surfaceMuted : palette.surface,
              radar: spot ? null : AppColors.brandGreen,
              you: spot ? null : AppColors.viewProfileBlue,
              spot: spot ? AppColors.brandGreen : null,
              edge: palette.surface,
            ),
          ),
          if (!spot)
            Center(
              child: Image.asset(
                AppIcons.mapPin(color.name),
                width: size * 26 / 68,
                height: size * 26 / 68,
                excludeFromSemantics: true,
              ),
            ),
        ],
      ),
    );
  }

  static Color _tone(Color light, AppPalette palette) =>
      palette.isDark ? Color.lerp(light, AppColors.mediaBlack, 0.62)! : light;
}

/// The map piece, drawn on a 68 dp grid and scaled to the box.
class _MapPainter extends CustomPainter {
  const _MapPainter({
    required this.ground,
    required this.park,
    required this.water,
    required this.road,
    required this.radar,
    required this.you,
    required this.spot,
    required this.edge,
  });

  final Color ground;
  final Color park;
  final Color water;
  final Color road;
  final Color? radar;
  final Color? you;
  final Color? spot;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 68;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(k);
    final paint = Paint();
    canvas.drawRect(const Rect.fromLTWH(0, 0, 68, 68), paint..color = ground);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-10, 40, 50, 40),
        const Radius.circular(16),
      ),
      paint..color = park,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(48, -8, 34, 30),
        const Radius.circular(12),
      ),
      paint..color = water,
    );
    canvas.drawRect(const Rect.fromLTWH(-6, 26, 90, 4), paint..color = road);
    canvas.drawRect(const Rect.fromLTWH(20, -6, 4, 90), paint..color = road);
    const centre = Offset(34, 34);
    if (radar case final green?) {
      final stroke = Paint()..style = PaintingStyle.stroke;
      canvas.drawCircle(
        centre,
        17,
        stroke
          ..strokeWidth = 2
          ..color = green.withValues(alpha: 0.7),
      );
      canvas.drawCircle(
        centre,
        26,
        stroke
          ..strokeWidth = 1.5
          ..color = green.withValues(alpha: 0.3),
      );
    }
    if (you case final blue?) {
      const at = Offset(12.5, 56.5);
      canvas.drawCircle(at, 5.5, paint..color = edge);
      canvas.drawCircle(at, 3.5, paint..color = blue);
    }
    if (spot case final green?) {
      canvas.drawCircle(centre, 14, paint..color = edge);
      canvas.drawCircle(centre, 10, paint..color = green);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.ground != ground ||
      old.park != park ||
      old.water != water ||
      old.road != road ||
      old.radar != radar ||
      old.you != you ||
      old.spot != spot ||
      old.edge != edge;
}
