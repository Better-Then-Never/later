// Draws the sheet of the icons the owner still has to draw: one big PNG with
// a numbered empty square per icon and, above it, the stand-in the app uses
// now. The owner draws in the squares; the squares are then cut out by the
// places written to the JSON next to it. Not part of the test suite:
//
//   flutter test tool/dev/icon_sheet_test.dart
//
// Writes build/icon-sheet/later_icons_to_draw.png and .json.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// File name of the future asset, what it is, where it shows, the stand-in.
const _icons = <(String, String, String, IconData)>[
  (
    'reaction_laugh',
    'Laugh',
    'Reaction on an opened capsule',
    Icons.sentiment_very_satisfied,
  ),
  (
    'reaction_wow',
    'Wow',
    'Reaction on an opened capsule',
    Icons.sentiment_satisfied,
  ),
  (
    'reaction_sad',
    'Sad',
    'Reaction on an opened capsule',
    Icons.sentiment_dissatisfied,
  ),
  (
    'reaction_fire',
    'Fire',
    'Reaction on an opened capsule',
    Icons.local_fire_department,
  ),
  (
    'reaction_clap',
    'Clap / celebrate',
    'Reaction on an opened capsule',
    Icons.celebration,
  ),
  ('more', 'More (three dots)', 'Opened capsule, action bar', Icons.more_horiz),
  (
    'locked_capsule',
    'Locked capsule',
    "Friend's capsules, chat bubble",
    Icons.lock_clock,
  ),

  (
    'view_full',
    'Eye: view full',
    'Profile photo pop-up',
    Icons.visibility_outlined,
  ),
  ('delete', 'Bin: delete', 'Profile pop-ups', Icons.delete_outline),
  ('block', 'Block', 'Friend / stranger menu', Icons.block),
  ('report', 'Flag: report', 'Friend / stranger menu', Icons.flag_outlined),
  ('edit', 'Pencil: edit', 'About me on the profile', Icons.edit_rounded),
  (
    'info',
    'Info (outline)',
    'Delete account, sign-in notes',
    Icons.info_outline,
  ),
  ('verified', 'Verified mark', 'Next to a name', Icons.verified),

  ('toast_done', 'Done', 'Pop-up message: success', Icons.check_circle),
  ('toast_error', 'Error', 'Pop-up message: problem', Icons.error),
  ('toast_info', 'Info (filled)', 'Pop-up message: note', Icons.info),
  ('photo_placeholder', 'Picture', 'Notification without a photo', Icons.image),
  (
    'flame',
    'Flame',
    'Streak on the profile + badge',
    Icons.local_fire_department,
  ),
  ('badge_camera', 'Camera', 'Achievement badge', Icons.photo_camera),
  (
    'badge_collection',
    'Pile of photos',
    'Achievement badge',
    Icons.collections,
  ),

  ('badge_world', 'Globe', 'Achievement badge', Icons.public),
  ('badge_layers', 'Layers / motion', 'Achievement badge', Icons.animation),
  ('badge_compass', 'Compass', 'Achievement badge', Icons.explore),
  (
    'badge_plane',
    'Plane taking off',
    'Achievement badge',
    Icons.flight_takeoff,
  ),
  ('badge_heart', 'Heart', 'Achievement badge', Icons.favorite),
  ('badge_chat', 'Chat bubble', 'Achievement badge', Icons.chat_bubble),
  ('badge_group', 'People', 'Achievement badge', Icons.group),

  ('badge_night', 'Moon', 'Achievement badge', Icons.nightlight),
  ('badge_sunrise', 'Sunrise', 'Achievement badge', Icons.wb_twilight),
  ('badge_eye', 'Eye (filled)', 'Achievement badge', Icons.visibility),
  ('flash_on', 'Flash on', 'QR scanner', Icons.flash_on),
  ('flash_off', 'Flash off', 'QR scanner', Icons.flash_off),
];

const _columns = 7;
const _cellW = 600.0, _cellH = 780.0, _square = 512.0;
const _head = 420.0, _labelH = 210.0;
const _ink = Color(0xFF111111), _soft = Color(0xFF8A8A8A);
const _line = Color(0xFFBDBDBD);

/// The app's own drawings, for the weight of the line.
const _style = [
  'assets/icons/profile/settings.png',
  'assets/icons/profile/share_black.png',
  'assets/icons/profile/my_friends_black.png',
  'assets/icons/profile/notifications_black.png',
  'assets/icons/capsule/favorites.png',
];

Future<void> _font(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File(file).readAsBytesSync())),
    );
  }
  await loader.load();
}

TextStyle _text(double size, {bool bold = false, Color colour = _ink}) =>
    TextStyle(
      fontFamily: 'Sheet',
      fontSize: size,
      height: 1.2,
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      color: colour,
      decoration: TextDecoration.none,
    );

Rect _squareOf(int i) {
  final column = i % _columns, row = i ~/ _columns;
  return Rect.fromLTWH(
    column * _cellW + (_cellW - _square) / 2,
    _head + row * _cellH + _labelH,
    _square,
    _square,
  );
}

void main() {
  testWidgets('the sheet of icons to draw', (tester) async {
    final flutter = Platform.environment['FLUTTER_ROOT']!;
    await _font('MaterialIcons', [
      '$flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    ]);
    await _font('Sheet', [
      'assets/fonts/inria_sans/InriaSans-Regular.ttf',
      'assets/fonts/inria_sans/InriaSans-Bold.ttf',
    ]);
    final rows = (_icons.length / _columns).ceil();
    final size = Size(_columns * _cellW, _head + rows * _cellH + 40);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final style = <ui.Image>[];
    await tester.runAsync(() async {
      for (final file in _style) {
        final codec = await ui.instantiateImageCodec(
          File(file).readAsBytesSync(),
        );
        style.add((await codec.getNextFrame()).image);
      }
    });

    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: key,
          child: ColoredBox(
            color: const Color(0xFFFFFFFF),
            child: Stack(
              children: [
                Positioned(
                  left: 44,
                  top: 50,
                  child: Text(
                    'Later · icons to draw',
                    style: _text(84, bold: true),
                  ),
                ),
                Positioned(
                  left: 44,
                  top: 170,
                  width: 2500,
                  child: Text(
                    'Draw each icon on a new layer over the pale one in its '
                    'square (512 × 512), then switch this layer off and '
                    'export a PNG. Keep the canvas size and do not move '
                    'anything. Colours are welcome where the icon is '
                    'coloured (reactions, flame, pop-up messages); the rest '
                    'in black.',
                    style: _text(38, colour: _soft),
                  ),
                ),
                Positioned(
                  right: 44,
                  top: 40,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Your line, for comparison',
                        style: _text(34, colour: _soft),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          for (final file in style)
                            Padding(
                              padding: const EdgeInsets.only(left: 28),
                              child: RawImage(
                                image: file,
                                width: 256,
                                height: 256,
                                fit: BoxFit.contain,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                for (var i = 0; i < _icons.length; i++) ...[
                  Positioned(
                    left: _squareOf(i).left,
                    top: _squareOf(i).top - _labelH + 40,
                    width: _square,
                    height: _labelH - 60,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(_icons[i].$4, size: 120, color: _ink),
                        const SizedBox(width: 24),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${i + 1}. ${_icons[i].$2}',
                                style: _text(38, bold: true),
                                maxLines: 2,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _icons[i].$3,
                                style: _text(28, colour: _soft),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // The stand-in inside its square, pale: the owner draws over
                  // it on a layer of their own and switches this one off.
                  Positioned.fromRect(
                    rect: _squareOf(i),
                    child: Center(
                      child: Icon(
                        _icons[i].$4,
                        size: 400,
                        color: const Color(0xFFCFCFCF),
                      ),
                    ),
                  ),
                  // The frame lies just outside the square: it is not cut.
                  Positioned.fromRect(
                    rect: _squareOf(i).inflate(3),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: _line, width: 3),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final out = Directory('build/icon-sheet')..createSync(recursive: true);
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${out.path}/later_icons_to_draw.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    File('${out.path}/later_icons_to_draw.json').writeAsStringSync(
      const JsonEncoder.withIndent('  ').convert({
        'width': size.width.round(),
        'height': size.height.round(),
        'icons': [
          for (var i = 0; i < _icons.length; i++)
            {
              'number': i + 1,
              'name': _icons[i].$1,
              'what': _icons[i].$2,
              'x': _squareOf(i).left.round(),
              'y': _squareOf(i).top.round(),
              'size': _square.round(),
            },
        ],
      }),
    );
  });
}
