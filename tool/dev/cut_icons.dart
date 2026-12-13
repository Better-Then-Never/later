// Cuts the owner's drawings out of the icon sheet (tool/dev/icon_sheet_test.dart):
//
//   dart run tool/dev/cut_icons.dart <drawn sheet.png> [out dir]
//
// Reads the squares from build/icon-sheet/later_icons_to_draw.json, writes
// one PNG per icon (400 × 400 black, or 512 × 512 as drawn when coloured) and says where each drawing lies in its square.
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;

void main(List<String> args) {
  final sheet = img.decodePng(File(args[0]).readAsBytesSync())!;
  final out = Directory(args.length > 1 ? args[1] : 'build/icon-cut/icons')
    ..createSync(recursive: true);
  final spec =
      jsonDecode(
            File(
              'build/icon-sheet/later_icons_to_draw.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  if (sheet.width != spec['width'] || sheet.height != spec['height']) {
    stderr.writeln('The sheet is ${sheet.width} x ${sheet.height}.');
    exitCode = 1;
    return;
  }
  final inSquare = List.filled(sheet.width * sheet.height, false);
  for (final icon in (spec['icons'] as List).cast<Map<String, dynamic>>()) {
    final x = icon['x'] as int,
        y = icon['y'] as int,
        size = icon['size'] as int;
    final cut = img.copyCrop(sheet, x: x, y: y, width: size, height: size);
    var l = size, t = size, r = -1, b = -1, coloured = 0, ink = 0;
    for (var py = 0; py < size; py++) {
      for (var px = 0; px < size; px++) {
        inSquare[(y + py) * sheet.width + x + px] = true;
        final p = cut.getPixel(px, py);
        if (p.a < 16) continue;
        ink++;
        if (p.r > 60 || p.g > 60 || p.b > 60) coloured++;
        if (px < l) l = px;
        if (px > r) r = px;
        if (py < t) t = py;
        if (py > b) b = py;
      }
    }
    // The asset. A black drawing: the middle 400 px (the size the stand-in
    // was drawn at, so it is as big as the Material icon it replaces), pure
    // black, nearly solid ink made solid (a brush leaves the fill a little
    // thin). A coloured drawing: the whole square as drawn (it may reach
    // past the middle); DrawnIcon shows it 512/400 bigger to match.
    var asset = cut;
    if (coloured == 0) {
      asset = img.copyCrop(cut, x: 56, y: 56, width: 400, height: 400);
      for (final p in asset) {
        final a = p.a >= 200 ? 255 : p.a;
        p
          ..r = 0
          ..g = 0
          ..b = 0
          ..a = a;
      }
    }
    File(
      '${out.path}/${icon['name']}.png',
    ).writeAsBytesSync(img.encodePng(asset));
    final edge = l == 0 || t == 0 || r == size - 1 || b == size - 1;
    stdout.writeln(
      '${icon['number'].toString().padLeft(2)} ${(icon['name'] as String).padRight(18)}'
      ' ${ink == 0 ? 'EMPTY' : 'x $l..$r  y $t..$b  ${r - l + 1}x${b - t + 1}'}'
      '${edge ? '  TOUCHES THE EDGE' : ''}'
      '${coloured > 0 ? '  not black: $coloured px' : ''}',
    );
  }
  var outside = 0;
  for (var y = 0; y < sheet.height; y++) {
    for (var x = 0; x < sheet.width; x++) {
      if (!inSquare[y * sheet.width + x] && sheet.getPixel(x, y).a >= 16) {
        outside++;
      }
    }
  }
  stdout.writeln('ink outside the squares: $outside px');
}
