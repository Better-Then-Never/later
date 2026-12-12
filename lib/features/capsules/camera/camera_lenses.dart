import 'dart:io';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

import '../../../core/logging/app_logger.dart';

/// What one camera of the phone sees (Android: LensChannel.kt).
class CameraLens {
  const CameraLens({
    required this.id,
    required this.facing,
    required this.focal,
    required this.sensorWidth,
    required this.sensorHeight,
  });

  /// The camera's id: the plugin's [CameraDescription.name] on Android.
  final String id;

  /// "back", "front" or "external".
  final String facing;
  final double focal;
  final double sensorWidth;
  final double sensorHeight;

  /// How narrow the lens looks: the focal length over the sensor's diagonal.
  /// Smaller is wider.
  double get reach =>
      focal /
      math.sqrt(sensorWidth * sensorWidth + sensorHeight * sensorHeight);
}

/// The wide lens next to a main camera, and how much wider it is.
class WideLens {
  const WideLens(this.camera, this.zoom);

  final CameraDescription camera;

  /// Its view as a zoom of the main camera: about 0.5.
  final double zoom;
}

/// Which of the phone's cameras is the wide one. Many phones (Samsung among
/// them) do not offer it as a zoom below 1× of the main camera but as a
/// camera of its own, so ".5" means switching to it (camera rework).
abstract final class CameraLenses {
  static const _channel = MethodChannel('later.app/camera');

  /// The wide camera beside [main] among [cameras], if the phone has one.
  static Future<WideLens?> wideFor(
    CameraDescription main,
    List<CameraDescription> cameras,
  ) async {
    final same = [
      for (final c in cameras)
        if (c.lensDirection == main.lensDirection && c.name != main.name) c,
    ];
    if (same.isEmpty) return null;
    if (!Platform.isAndroid) {
      // The iPhone's plugin names the lens itself.
      for (final c in same) {
        if (c.lensType == CameraLensType.ultraWide) return WideLens(c, 0.5);
      }
      return null;
    }
    try {
      final raw = await _channel.invokeListMethod<Map<Object?, Object?>>(
        'lenses',
      );
      final lenses = [
        for (final m in raw ?? const <Map<Object?, Object?>>[])
          CameraLens(
            id: m['id']! as String,
            facing: m['facing']! as String,
            focal: (m['focal']! as num).toDouble(),
            sensorWidth: (m['sensorWidth']! as num).toDouble(),
            sensorHeight: (m['sensorHeight']! as num).toDouble(),
          ),
      ];
      final picked = pickWide(main.name, lenses);
      if (picked == null) return null;
      for (final c in same) {
        if (c.name == picked.$1) return WideLens(c, picked.$2);
      }
    } on PlatformException catch (e) {
      AppLogger.debug('Lenses unknown: ${e.code}');
    } on MissingPluginException {
      AppLogger.debug('Lenses unknown: no channel');
    }
    return null;
  }

  /// The id of the widest camera facing the same way as [mainId] and its
  /// view as a zoom of the main one, when it is clearly wider (0.3 to 0.85).
  static (String, double)? pickWide(String mainId, List<CameraLens> lenses) {
    CameraLens? main;
    for (final lens in lenses) {
      if (lens.id == mainId) main = lens;
    }
    if (main == null || main.reach <= 0) return null;
    (String, double)? best;
    for (final lens in lenses) {
      if (lens.id == mainId || lens.facing != main.facing) continue;
      final zoom = lens.reach / main.reach;
      if (zoom < 0.3 || zoom > 0.85) continue;
      if (best == null || zoom < best.$2) best = (lens.id, zoom);
    }
    // ".5", not ".52".
    return best == null ? null : (best.$1, (best.$2 * 10).round() / 10);
  }
}
