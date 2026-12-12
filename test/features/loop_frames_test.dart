import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:later/features/capsules/camera/loop_frames.dart';

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('loop_frames'));
  tearDown(() => dir.deleteSync(recursive: true));

  /// A photo red on its left half and blue on its right.
  String photo() {
    final picture = img.Image(width: 64, height: 32);
    img.fillRect(
      picture,
      x1: 0,
      y1: 0,
      x2: 31,
      y2: 31,
      color: img.ColorRgb8(255, 0, 0),
    );
    img.fillRect(
      picture,
      x1: 32,
      y1: 0,
      x2: 63,
      y2: 31,
      color: img.ColorRgb8(0, 0, 255),
    );
    final path = '${dir.path}/shot.jpg';
    File(path).writeAsBytesSync(img.encodeJpg(picture, quality: 100));
    return path;
  }

  testWidgets('a selfie is turned left to right, as it was seen', (
    tester,
  ) async {
    final path = photo();
    final turned = await tester.runAsync(
      () => LoopFrames.shrink(path, side: 2560, mirror: true),
    );
    expect(turned, isNot(path));
    final picture = img.decodeJpg(File(turned!).readAsBytesSync())!;
    expect((picture.width, picture.height), (64, 32));
    final left = picture.getPixel(8, 16), right = picture.getPixel(56, 16);
    expect(left.b, greaterThan(200));
    expect(left.r, lessThan(60));
    expect(right.r, greaterThan(200));
    expect(File(path).existsSync(), isFalse);
  });

  testWidgets('a frame from the back camera keeps its sides', (tester) async {
    final turned = await tester.runAsync(() => LoopFrames.shrink(photo()));
    final picture = img.decodeJpg(File(turned!).readAsBytesSync())!;
    expect(picture.getPixel(8, 16).r, greaterThan(200));
  });
}
