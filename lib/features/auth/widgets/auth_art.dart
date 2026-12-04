import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../passport/passport_cover.dart';
import '../../passport/passport_stamp.dart';
import 'auth_ui.dart';

/// The pictures of the sign-in pages (Figma "20 · Sign in rework", the
/// "Hero" panels): drawn, not photographed, from the app's own things:
/// the map, the pins, a postcard, the Passport and its stamps.
///
/// Every picture is laid out on the panel's Figma size and scaled to the
/// room it gets. [drift] is how far the page is from the middle of the
/// screen (-1 a page to the left, 1 to the right): the nearer things move
/// further, so the picture has depth while the pages slide.
abstract final class AuthArt {
  /// The Figma panel.
  static const size = Size(379, 372);

  /// The pins, by colour.
  static final pinRed = AppIcons.capsulePin('red');
  static final pinYellow = AppIcons.capsulePin('yellow');
  static final pinBlue = AppIcons.capsulePin('blue');
  static final pinGreen = AppIcons.capsulePin('green');
  static final pinOrange = AppIcons.capsulePin('orange');
  static final pinPurple = AppIcons.capsulePin('purple');
}

/// Lays a picture's [children] out on [size] and fits it to the room.
class _Canvas extends StatelessWidget {
  const _Canvas({required this.children, this.size = AuthArt.size});

  final List<Widget> children;
  final Size size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      fit: BoxFit.contain,
      child: SizedBox.fromSize(
        size: size,
        child: Stack(clipBehavior: Clip.none, children: children),
      ),
    ),
  );
}

/// A thing of a picture: at ([left], [top]), turned by [turn] degrees
/// round its top left corner (as Figma turns, anticlockwise positive), and
/// moved sideways by [depth] dp per page of [drift].
class _Layer extends StatelessWidget {
  const _Layer({
    required this.left,
    required this.top,
    required this.child,
    this.turn = 0,
    this.depth = 0,
    this.drift = 0,
  });

  final double left;
  final double top;
  final double turn;
  final double depth;
  final double drift;
  final Widget child;

  @override
  Widget build(BuildContext context) => Positioned(
    left: left + depth * drift,
    top: top,
    child: Transform.rotate(
      angle: -turn * math.pi / 180,
      alignment: Alignment.topLeft,
      child: child,
    ),
  );
}

class _Pin extends StatelessWidget {
  const _Pin(this.asset, this.size);

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Image.asset(asset, width: size, height: size);
}

/// A photo of hills by a lake under the sun, in the logo's colours
/// (Figma "Landscape", 200 x 150).
class LandscapePainter extends CustomPainter {
  const LandscapePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 150);
    const box = Rect.fromLTWH(0, 0, 200, 150);
    canvas.drawRect(
      box,
      Paint()
        ..shader = ui.Gradient.linear(
          const Offset(100, 0),
          const Offset(100, 150),
          const [AppColors.artSkyTop, AppColors.artSkyBottom],
        ),
    );
    canvas.drawCircle(
      const Offset(150, 42),
      17,
      Paint()..color = AppColors.placeYellow,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 100)
        ..lineTo(38, 60)
        ..lineTo(66, 88)
        ..lineTo(98, 46)
        ..lineTo(140, 94)
        ..lineTo(168, 74)
        ..lineTo(200, 98)
        ..lineTo(200, 150)
        ..lineTo(0, 150)
        ..close(),
      Paint()..color = AppColors.stampGreen,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 116)
        ..cubicTo(40, 98, 80, 102, 120, 114)
        ..cubicTo(150, 122, 175, 110, 200, 104)
        ..lineTo(200, 150)
        ..lineTo(0, 150)
        ..close(),
      Paint()..color = AppColors.brandGreen,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 134)
        ..cubicTo(50, 126, 110, 140, 200, 128)
        ..lineTo(200, 150)
        ..lineTo(0, 150)
        ..close(),
      Paint()..color = AppColors.infoBlue,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(LandscapePainter oldDelegate) => false;
}

/// A corner of a town's map: streets, blocks, a park and a river
/// (Figma "Map", 260 x 220).
class MapPatchPainter extends CustomPainter {
  const MapPatchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / 260, size.height / 220);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 260, 220),
      Paint()..color = AppColors.mapGroundLight,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-10, 156)
        ..cubicTo(40, 136, 70, 196, 130, 176)
        ..cubicTo(190, 156, 210, 196, 270, 176)
        ..lineTo(270, 230)
        ..lineTo(-10, 230)
        ..close(),
      Paint()..color = AppColors.artWater,
    );
    canvas.drawPath(
      Path()
        ..moveTo(150, -10)
        ..lineTo(270, -10)
        ..lineTo(270, 70)
        ..cubicTo(230, 90, 180, 70, 150, 40)
        ..close(),
      Paint()..color = AppColors.artPark,
    );
    final street = Paint()
      ..color = AppColors.onAccent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawLine(const Offset(-10, 60), const Offset(270, 110), street);
    canvas.drawLine(const Offset(90, -10), const Offset(60, 230), street);
    canvas.drawPath(
      Path()
        ..moveTo(190, -10)
        ..lineTo(160, 130)
        ..lineTo(200, 230),
      street..strokeWidth = 8,
    );
    final block = Paint()..color = AppColors.artBlock;
    for (final r in const [
      Rect.fromLTWH(14, 12, 52, 30),
      Rect.fromLTWH(108, 14, 34, 44),
      Rect.fromLTWH(100, 98, 46, 34),
      Rect.fromLTWH(12, 88, 48, 40),
      Rect.fromLTWH(190, 120, 50, 26),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, const Radius.circular(5)),
        block,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(MapPatchPainter oldDelegate) => false;
}

/// A closed envelope in the pins' bold outline (Figma "Envelope",
/// 200 x 140).
class EnvelopePainter extends CustomPainter {
  const EnvelopePainter({required this.paper, required this.ink});

  final Color paper;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 200, size.height / 140);
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 3, 194, 134),
      const Radius.circular(16),
    );
    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(body, Paint()..color = paper);
    canvas.drawRRect(body, line);
    canvas.drawLine(const Offset(8, 130), const Offset(76, 66), line);
    canvas.drawLine(const Offset(192, 130), const Offset(124, 66), line);
    canvas.drawPath(
      Path()
        ..moveTo(8, 12)
        ..lineTo(88, 78)
        ..cubicTo(95, 84, 105, 84, 112, 78)
        ..lineTo(192, 12),
      line,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(EnvelopePainter oldDelegate) =>
      oldDelegate.paper != paper || oldDelegate.ink != ink;
}

/// A closed padlock (Figma "lock", 24 x 24).
class LockPainter extends CustomPainter {
  const LockPainter({required this.ink, required this.hole});

  final Color ink;
  final Color hole;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(4, 10.5, 16, 11),
        const Radius.circular(3),
      ),
      Paint()..color = ink,
    );
    canvas.drawPath(
      Path()
        ..moveTo(7.5, 10.5)
        ..lineTo(7.5, 7.5)
        ..cubicTo(7.5, 5, 9.5, 3, 12, 3)
        ..cubicTo(14.5, 3, 16.5, 5, 16.5, 7.5)
        ..lineTo(16.5, 10.5),
      Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(const Offset(12, 16), 1.8, Paint()..color = hole);
    canvas.restore();
  }

  @override
  bool shouldRepaint(LockPainter oldDelegate) =>
      oldDelegate.ink != ink || oldDelegate.hole != hole;
}

/// A printed photo with a line written under it, upright like the photos
/// the app takes (owner, 4 Dec). [locked]: the photo is out of focus
/// behind a veil, a padlock on it.
class _Postcard extends StatelessWidget {
  const _Postcard({
    required this.width,
    required this.photoHeight,
    required this.caption,
    this.locked = false,
  });

  final double width;
  final double photoHeight;
  final String caption;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    Widget photo = SizedBox(
      width: width - 16,
      height: photoHeight,
      child: const FittedBox(
        fit: BoxFit.cover,
        // The part of the view with the sun in it.
        alignment: Alignment(0.44, 0),
        clipBehavior: Clip.hardEdge,
        child: CustomPaint(size: Size(200, 150), painter: LandscapePainter()),
      ),
    );
    if (locked) {
      photo = Stack(
        alignment: Alignment.center,
        children: [
          ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 4.5, sigmaY: 4.5),
            child: photo,
          ),
          Positioned.fill(
            child: ColoredBox(color: palette.surface.withValues(alpha: 0.3)),
          ),
          Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.surface,
              shape: BoxShape.circle,
              boxShadow: AuthStyle.cardShadow(context),
            ),
            child: CustomPaint(
              size: const Size.square(26),
              painter: LockPainter(
                ink: palette.textPrimary,
                hole: palette.surface,
              ),
            ),
          ),
        ],
      );
    }
    return Container(
      width: width,
      height: photoHeight + 44,
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: palette.shadowRaised,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(7), child: photo),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AuthStyle.label(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Leave a moment where it happened": a map, a pin in it and the photo
/// left there.
class LeaveArt extends StatelessWidget {
  const LeaveArt({super.key, required this.caption, this.drift = 0});

  /// Written under the photo ("Kraków, 4 Dec").
  final String caption;
  final double drift;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _Canvas(
      children: [
        _Layer(
          left: 30,
          top: 84,
          turn: 5,
          depth: 10,
          drift: drift,
          child: Container(
            width: 236,
            height: 200,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: palette.surface, width: 5),
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              boxShadow: AuthStyle.softShadow(context),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: const CustomPaint(painter: MapPatchPainter()),
            ),
          ),
        ),
        _Layer(
          left: 314,
          top: 36,
          depth: 18,
          drift: drift,
          child: _Pin(AuthArt.pinYellow, 36),
        ),
        _Layer(
          left: 30,
          top: 312,
          depth: 18,
          drift: drift,
          child: _Pin(AuthArt.pinBlue, 30),
        ),
        _Layer(
          left: 104,
          top: 92,
          depth: 26,
          drift: drift,
          child: _Pin(AuthArt.pinRed, 84),
        ),
        _Layer(
          left: 212,
          top: 128,
          turn: -7,
          depth: 42,
          drift: drift,
          child: _Postcard(width: 136, photoHeight: 164, caption: caption),
        ),
      ],
    );
  }
}

/// "Friends open it when they get there": the photo locked, a friend on
/// the way.
class OpenArt extends StatelessWidget {
  const OpenArt({
    super.key,
    required this.caption,
    required this.friend,
    required this.initial,
    this.drift = 0,
  });

  /// Under the locked photo ("Waiting for you here").
  final String caption;

  /// On the pill ("Bob is 350 m away") and the letter of its picture.
  final String friend;
  final String initial;
  final double drift;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _Canvas(
      children: [
        _Layer(
          left: 36,
          top: 40,
          depth: 18,
          drift: drift,
          child: _Pin(AuthArt.pinPurple, 30),
        ),
        _Layer(
          left: 322,
          top: 250,
          depth: 18,
          drift: drift,
          child: _Pin(AuthArt.pinGreen, 34),
        ),
        _Layer(
          left: 96,
          top: 44,
          turn: 4,
          depth: 14,
          drift: drift,
          child: _Postcard(
            width: 180,
            photoHeight: 200,
            caption: caption,
            locked: true,
          ),
        ),
        Positioned(
          left: 0 + 40 * drift,
          right: 0 - 40 * drift,
          top: 306,
          child: Center(
            child: Container(
              padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(22),
                boxShadow: AuthStyle.cardShadow(context),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.warningOrange,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      initial,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.bold,
                        height: 1.3,
                        color: AppColors.onAccent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    friend,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                      color: palette.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "Every town is a stamp in your Passport": the Passport and three
/// stamps beside it.
class PassportArt extends StatelessWidget {
  const PassportArt({super.key, this.drift = 0});

  final double drift;

  /// The Passport's page (docs/passport/SPEC.md) and how small it is here.
  static const _page = Size(328, 596);
  static const _scale = 0.46;

  @override
  Widget build(BuildContext context) {
    Widget stamp(int style, String town, String date, String count) =>
        PassportStamp(
          style: PassportStampStyle.at(style),
          town: town,
          date: date,
          count: count,
        );
    return _Canvas(
      children: [
        _Layer(
          left: 52,
          top: 54,
          turn: 6,
          depth: 12,
          drift: drift,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: AppColors.passportShadow,
                  blurRadius: 18,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: SizedBox(
              width: _page.width * _scale,
              height: _page.height * _scale,
              child: FittedBox(
                child: SizedBox.fromSize(
                  size: _page,
                  child: const PassportCover(holder: '', totals: ''),
                ),
              ),
            ),
          ),
        ),
        _Layer(
          left: 222,
          top: 46,
          turn: -8,
          depth: 30,
          drift: drift,
          child: Transform.scale(
            scale: 0.86,
            alignment: Alignment.topLeft,
            child: stamp(0, 'Warszawa', '18 Oct 26', '3 capsules'),
          ),
        ),
        _Layer(
          left: 250,
          top: 152,
          turn: 10,
          depth: 38,
          drift: drift,
          child: Transform.scale(
            scale: 0.8,
            alignment: Alignment.topLeft,
            child: stamp(1, 'Roma', '02 May 26', '4 capsules'),
          ),
        ),
        _Layer(
          left: 206,
          top: 262,
          turn: -5,
          depth: 46,
          drift: drift,
          child: Transform.scale(
            scale: 0.8,
            alignment: Alignment.topLeft,
            child: stamp(4, 'Barcelona', '14 Jun 26', '5 capsules'),
          ),
        ),
      ],
    );
  }
}

/// A letter on its way, with a green "sent" check (the email pages).
class EnvelopeArt extends StatelessWidget {
  const EnvelopeArt({super.key});

  static const _size = Size(379, 300);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _Canvas(
      size: _size,
      children: [
        _Layer(left: 40, top: 34, child: _Pin(AuthArt.pinYellow, 34)),
        _Layer(left: 306, top: 222, child: _Pin(AuthArt.pinRed, 38)),
        _Layer(
          left: 84,
          top: 86,
          turn: -5,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: AuthStyle.softShadow(context),
            ),
            child: const CustomPaint(
              size: Size(200, 140),
              painter: EnvelopePainter(
                paper: AppColors.onAccent,
                ink: AppColors.artInk,
              ),
            ),
          ),
        ),
        _Layer(
          left: 254,
          top: 64,
          child: Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.brandGreen,
              shape: BoxShape.circle,
              border: Border.all(color: palette.surface, width: 4),
            ),
            child: Image.asset(
              AppIcons.profileDone,
              width: 28,
              height: 28,
              color: AppColors.onAccent,
            ),
          ),
        ),
      ],
    );
  }
}

/// What a permission is for: its icon on a white disc, two pins around.
class PermissionArt extends StatelessWidget {
  const PermissionArt({
    super.key,
    required this.icon,
    required this.pins,
    this.drift = 0,
  });

  /// One of the app's icons (AppIcons).
  final String icon;

  /// Top left and bottom right.
  final (String, String) pins;
  final double drift;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return _Canvas(
      children: [
        _Layer(
          left: 44,
          top: 52,
          depth: 22,
          drift: drift,
          child: _Pin(pins.$1, 40),
        ),
        _Layer(
          left: 300,
          top: 280,
          depth: 22,
          drift: drift,
          child: _Pin(pins.$2, 32),
        ),
        _Layer(
          left: 105.5,
          top: 102,
          depth: 8,
          drift: drift,
          child: Container(
            width: 168,
            height: 168,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.surface,
              shape: BoxShape.circle,
              boxShadow: AuthStyle.softShadow(context),
            ),
            child: Image.asset(icon, width: 88, height: 88),
          ),
        ),
      ],
    );
  }
}

/// The new user's stamp on the profile step: their initial on green,
/// in the Classic stamp's perforated white frame, turned a little.
class InitialStamp extends StatelessWidget {
  const InitialStamp({super.key, required this.initial});

  final String initial;

  static const size = 104.0;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: 3 * math.pi / 180,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _StampFrame(
          paper: AppColors.onAccent,
          shadow: context.palette.shadowCard,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: ColoredBox(
            color: AppColors.brandGreen,
            child: Center(
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                child: Text(
                  initial,
                  key: ValueKey(initial),
                  style: AppTextStyles.body.copyWith(
                    fontSize: 32,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// White stamp paper with a perforated edge: half circles bitten out all
/// round.
class _StampFrame extends CustomPainter {
  const _StampFrame({required this.paper, required this.shadow});

  final Color paper;
  final Color shadow;

  @override
  void paint(Canvas canvas, Size size) {
    const teeth = 9;
    final r = size.width / (teeth * 2 + 1) / 1.6;
    var path = Path()..addRect(Offset.zero & size);
    final holes = Path();
    for (var i = 0; i <= teeth; i++) {
      final t = size.width * i / teeth;
      for (final c in [
        Offset(t, 0),
        Offset(t, size.height),
        Offset(0, t),
        Offset(size.width, t),
      ]) {
        holes.addOval(Rect.fromCircle(center: c, radius: r));
      }
    }
    path = Path.combine(PathOperation.difference, path, holes);
    canvas.drawShadow(path.shift(const Offset(0, 2)), shadow, 4, true);
    canvas.drawPath(path, Paint()..color = paper);
  }

  @override
  bool shouldRepaint(_StampFrame oldDelegate) =>
      oldDelegate.paper != paper || oldDelegate.shadow != shadow;
}

/// App icons the pictures use, so pages need not know asset paths.
abstract final class AuthArtIcons {
  static const camera = AppIcons.cameraFull;
  static const location = AppIcons.capsuleLocation;
  static const notifications = AppIcons.notificationsBlackFull;
}
