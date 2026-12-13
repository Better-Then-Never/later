import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/animation.dart';
import 'package:flutter/services.dart';

import '../../../core/assets/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/models/capsule.dart';
import '../selected_pin.dart';

/// A tapped pin is disturbed (owner, 13 Dec): its clock's hands spin round
/// a few times and stars pop in and out around it while it floats. At rest
/// a pin has no stars.
///
/// The map draws both as pictures over the pin, a frame at a time: the
/// hands on a patch of the clock's face (one set for every colour: the
/// pins are cut to the same canvas, tool/make_map_pin_parts.dart), the
/// stars in the pin's colour on a canvas a little bigger than the pin. Both
/// stand on the pin's spot like the pin, so the pin's pose (size, lift,
/// lean) is theirs too.
abstract final class MapPinFx {
  /// The hands' spin, done before the pin's sway ends (a pin shown without
  /// its jump starts there, hands at rest).
  static const spinMs = 800;

  /// The long hand goes round [_turns] times, the short one once.
  static const handFrames = 72;
  static const _turns = 3;

  /// The stars' loop.
  // Slow and few (owner, 13 Dec: they blinked too much): a star takes a
  // good second to come and go, and mostly one is there at a time.
  static const starFrames = 40;
  static const starFrameMs = 100;
  static const _starsFromMs = 60;

  static String handsName(int frame) => 'fx_hands_$frame';
  static String starsName(CapsuleColor color, int frame) =>
      'fx_stars_${color.name}_$frame';

  /// The hands' frame [ms] after the tap: fast, then slowing into rest.
  static int handsFrameAt(int ms) {
    if (ms <= 0 || ms >= spinMs) return 0;
    final turned = Curves.easeOutCubic.transform(ms / spinMs);
    return (turned * handFrames).round() % handFrames;
  }

  /// The stars' frame [ms] after the tap; null before the first star.
  static int? starsFrameAt(int ms) => ms < _starsFromMs
      ? null
      : ((ms - _starsFromMs) ~/ starFrameMs) % starFrames;

  // The pin's artwork (457 px, tool/make_map_pin_parts.dart): the face, and
  // the hands as they are drawn at rest.
  static const _art = 457.0;
  static const _face = Offset(231, 200);
  static const _faceRadius = 72.0;
  static const _faceWhite = AppColors.pinFace;
  static const _pivot = Offset(227, 206);
  static const _long = 49.0;
  static const _short = 32.0;
  static const _stroke = 18.0;

  static String bareName(CapsuleColor color) => 'fx_bare_${color.name}';

  /// The pin of [color] with an empty face: what stands under the turning
  /// hands. (A white patch over the drawn hands would do on a solid pin,
  /// not on a see-through one, far out: owner, 13 Dec.)
  static Future<MapEntry<String, Uint8List>> bare(
    CapsuleColor color,
    double ratio,
  ) async {
    final side = SelectedPin.side * ratio;
    final data = await rootBundle.load(AppIcons.mapPinPlain(color.name));
    final codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: side.round(),
    );
    final pin = (await codec.getNextFrame()).image;
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder)
      ..drawImage(pin, Offset.zero, ui.Paint())
      ..scale(side / _art)
      ..drawCircle(
        _face,
        _faceRadius,
        ui.Paint()
          ..color = _faceWhite
          ..isAntiAlias = true,
      );
    return MapEntry(bareName(color), await _png(recorder, side, side));
  }

  /// The hands in every frame of their spin, on the pin's own canvas.
  static Future<Map<String, Uint8List>> hands(double ratio) async {
    final side = SelectedPin.side * ratio;
    final k = side / _art;
    final entries = await Future.wait([
      for (var f = 0; f < handFrames; f++)
        () async {
          final recorder = ui.PictureRecorder();
          final canvas = ui.Canvas(recorder)..scale(k);
          final ink = ui.Paint()
            ..color = AppColors.mediaBlack
            ..strokeWidth = _stroke
            ..strokeCap = ui.StrokeCap.round
            ..isAntiAlias = true;
          final short = 2 * math.pi * f / handFrames;
          final long = short * _turns;
          canvas
            // Up at rest.
            ..drawLine(
              _pivot,
              _pivot + Offset(math.sin(long), -math.cos(long)) * _long,
              ink,
            )
            // To the right at rest.
            ..drawLine(
              _pivot,
              _pivot + Offset(math.cos(short), math.sin(short)) * _short,
              ink,
            );
          return MapEntry(handsName(f), await _png(recorder, side, side));
        }(),
    ]);
    return Map.fromEntries(entries);
  }

  /// The stars' canvas (dp): the pin's square stands at its bottom, in the
  /// middle.
  static const _width = 84.0;
  static const _height = 74.0;

  /// The middle of the pin's round body on that canvas.
  static const _body = Offset(_width / 2, _height - SelectedPin.side + 21.5);

  /// Each star: where around the pin (degrees from the right, clockwise, and
  /// how far, dp), how big (dp), and when in the loop it is there (0 to 1).
  /// The first two are where the pin's drawing has its stars.
  static const _stars = <(double, double, double, double)>[
    (-35, 27, 9, 0.00),
    (150, 27, 8.5, 0.22),
    (-125, 27, 7, 0.45),
    (20, 27, 7.5, 0.67),
  ];

  /// How long a star is there, of the loop. The last one is gone before the
  /// loop ends: the first picture, at the tap, has no star (a star from the
  /// loop's end blinked there, bottom right: owner, 13 Dec).
  static const _starLife = 0.32;

  /// The stars of [color] in every frame of their loop.
  static Future<Map<String, Uint8List>> stars(
    CapsuleColor color,
    double ratio,
  ) async {
    final data = await rootBundle.load(AppIcons.mapPinStar(color.name));
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    final star = (await codec.getNextFrame()).image;
    final from =
        Offset.zero & Size(star.width.toDouble(), star.height.toDouble());
    final paint = ui.Paint()..filterQuality = ui.FilterQuality.medium;
    final entries = await Future.wait([
      for (var f = 0; f < starFrames; f++)
        () async {
          final recorder = ui.PictureRecorder();
          final canvas = ui.Canvas(recorder)..scale(ratio);
          final at = f / starFrames;
          for (final (degrees, far, size, start) in _stars) {
            final life = ((at - start) % 1) / _starLife;
            if (life >= 1) continue;
            // Pops in a little past its size, then shrinks away.
            final grown = math.sin(math.pi * life);
            final scale = grown <= 0 ? 0.0 : math.pow(grown, 0.7).toDouble();
            if (scale < 0.05) continue;
            final angle = degrees * math.pi / 180;
            final spot = _body + Offset(math.cos(angle), math.sin(angle)) * far;
            canvas
              ..save()
              ..translate(spot.dx, spot.dy)
              ..rotate((life - 0.5) * 0.9)
              ..drawImageRect(
                star,
                from,
                Rect.fromCenter(
                  center: Offset.zero,
                  width: size * scale,
                  height: size * scale * star.height / star.width,
                ),
                paint,
              )
              ..restore();
          }
          return MapEntry(
            starsName(color, f),
            await _png(recorder, _width * ratio, _height * ratio),
          );
        }(),
    ]);
    return Map.fromEntries(entries);
  }

  static Future<Uint8List> _png(
    ui.PictureRecorder recorder,
    double width,
    double height,
  ) async {
    final image = await recorder.endRecording().toImage(
      width.round(),
      height.round(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    return bytes!.buffer.asUint8List();
  }
}
