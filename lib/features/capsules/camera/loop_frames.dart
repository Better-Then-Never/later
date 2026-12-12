import 'dart:io';
import 'dart:isolate';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;

import '../../../core/logging/app_logger.dart';

/// A loop's frames are taken at the sensor's full size like a photo, so the
/// picture keeps its shape; they are shown small, so each is made smaller
/// straight away (camera rework). The phone's own decoder does the heavy
/// part, which takes a fraction of a second per frame.
abstract final class LoopFrames {
  /// A copy of the photo at [path] no longer than [side] on its long side,
  /// in place of the original; [path] itself when that cannot be done.
  static Future<String> shrink(String path, {int side = 1440}) async {
    try {
      final bytes = await File(path).readAsBytes();
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final codec = await ui.instantiateImageCodecWithSize(
        buffer,
        getTargetSize: (width, height) {
          final long = width > height ? width : height;
          if (long <= side) return ui.TargetImageSize(width: width);
          final scale = side / long;
          return ui.TargetImageSize(
            width: (width * scale).round(),
            height: (height * scale).round(),
          );
        },
      );
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final width = image.width, height = image.height;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      codec.dispose();
      if (data == null) return path;
      final rgba = data.buffer;
      final jpeg = await Isolate.run(
        () => img.encodeJpg(
          img.Image.fromBytes(
            width: width,
            height: height,
            bytes: rgba,
            numChannels: 4,
          ),
          quality: 88,
        ),
      );
      final small = path.replaceFirst(RegExp(r'\.\w+$'), '_s.jpg');
      await File(small).writeAsBytes(jpeg, flush: true);
      if (small != path) await File(path).delete();
      return small;
    } catch (e) {
      AppLogger.debug('Loop frame kept at full size: $e');
      return path;
    }
  }
}
