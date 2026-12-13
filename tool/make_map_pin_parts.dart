// Takes the map pins apart for the pin's tap animation (stars that twinkle,
// clock hands that spin): from assets/icons/map/pin_<colour>.png makes
//
//   assets/icons/map/parts/plain_<colour>.png  the pin without its stars, on a
//                                              457 px canvas with the clock's
//                                              face at (231, 200) in every
//                                              colour
//   assets/icons/map/parts/star_<colour>.png   one star
//
// and prints where the clock's face and hands are (MapPinArt's numbers).
//
//   dart run tool/make_map_pin_parts.dart
import 'dart:collection';
import 'dart:io';

import 'package:image/image.dart' as img;

const _colours = ['red', 'orange', 'yellow', 'green', 'blue', 'purple'];

void main() {
  Directory('assets/icons/map/parts').createSync(recursive: true);
  for (final colour in _colours) {
    final file = File('assets/icons/map/pin_$colour.png');
    if (!file.existsSync()) continue;
    final pin = img.decodePng(file.readAsBytesSync())!.convert(numChannels: 4);
    final w = pin.width, h = pin.height;
    // The pieces of ink: the pin is the biggest, the stars the rest.
    final label = List.filled(w * h, 0);
    final sizes = <int, int>{};
    final boxes = <int, List<int>>{};
    var next = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        if (label[y * w + x] != 0 || pin.getPixel(x, y).a < 40) continue;
        next++;
        final queue = Queue<int>()..add(y * w + x);
        label[y * w + x] = next;
        var n = 0;
        final box = [x, y, x, y];
        while (queue.isNotEmpty) {
          final p = queue.removeFirst();
          n++;
          final px = p % w, py = p ~/ w;
          if (px < box[0]) box[0] = px;
          if (py < box[1]) box[1] = py;
          if (px > box[2]) box[2] = px;
          if (py > box[3]) box[3] = py;
          for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
            final qx = px + dx, qy = py + dy;
            if (qx < 0 || qy < 0 || qx >= w || qy >= h) continue;
            final q = qy * w + qx;
            if (label[q] != 0 || pin.getPixel(qx, qy).a < 40) continue;
            label[q] = next;
            queue.add(q);
          }
        }
        sizes[next] = n;
        boxes[next] = box;
      }
    }
    final byPixels = sizes.keys.toList()
      ..sort((a, b) => sizes[b]!.compareTo(sizes[a]!));
    final main = byPixels.first;
    final stars = [
      for (final l in byPixels.skip(1))
        if (sizes[l]! > 400) l,
    ];
    // The body: only the pin (with the soft edge around it).
    final body = img.Image.from(pin);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var near = false;
        for (var dy = -2; dy <= 2 && !near; dy++) {
          for (var dx = -2; dx <= 2 && !near; dx++) {
            final qx = x + dx, qy = y + dy;
            if (qx < 0 || qy < 0 || qx >= w || qy >= h) continue;
            near = label[qy * w + qx] == main;
          }
        }
        if (!near) body.setPixelRgba(x, y, 0, 0, 0, 0);
      }
    }
    // The face: the white the middle of the pin stands in, grown from a
    // white pixel near the centre.
    bool white(int x, int y) {
      final p = pin.getPixel(x, y);
      return p.a > 200 && p.r > 225 && p.g > 225 && p.b > 225;
    }

    int? seed;
    final cx0 = boxes[main]![0] + (boxes[main]![2] - boxes[main]![0]) ~/ 2;
    for (var r = 0; r < 80 && seed == null; r++) {
      for (var dy = -r; dy <= r && seed == null; dy++) {
        for (var dx = -r; dx <= r && seed == null; dx++) {
          final x = cx0 + dx, y = h * 190 ~/ 457 + dy;
          if (white(x, y) && white(x + 3, y) && white(x, y + 3)) {
            seed = y * w + x;
          }
        }
      }
    }
    final face = <int>{seed!};
    final queue = Queue<int>()..add(seed);
    var l = w, t = h, r = 0, b = 0;
    while (queue.isNotEmpty) {
      final p = queue.removeFirst();
      final px = p % w, py = p ~/ w;
      if (px < l) l = px;
      if (py < t) t = py;
      if (px > r) r = px;
      if (py > b) b = py;
      for (final (dx, dy) in const [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final q = (py + dy) * w + px + dx;
        if (face.contains(q) || !white(px + dx, py + dy)) continue;
        face.add(q);
        queue.add(q);
      }
    }
    final fx = (l + r) / 2, fy = (t + b) / 2, fr = (r - l + b - t) / 4;
    // The hands: the dark inside the face. Whitened in the body.
    var hl = w, ht = h, hr = 0, hb = 0;
    for (var y = t; y <= b; y++) {
      for (var x = l; x <= r; x++) {
        final dx = x - fx, dy = y - fy;
        if (dx * dx + dy * dy > (fr - 1) * (fr - 1)) continue;
        final p = pin.getPixel(x, y);
        if (p.r < 225) {
          if (p.r < 90) {
            if (x < hl) hl = x;
            if (y < ht) ht = y;
            if (x > hr) hr = x;
            if (y > hb) hb = y;
          }
        }
      }
    }
    // Every colour on the same canvas with its clock's face in the same
    // place (the artwork's sizes differ a little): one set of hands fits
    // them all.
    const side = 457, faceX = 231, faceY = 200;
    final sx0 = faceX - fx.round(), sy0 = faceY - fy.round();
    final plain = img.Image(width: side, height: side, numChannels: 4);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = body.getPixel(x, y);
        if (p.a == 0) continue;
        final tx = x + sx0, ty = y + sy0;
        if (tx < 0 || ty < 0 || tx >= side || ty >= side) {
          throw StateError('$colour: the pin leaves the canvas at $tx, $ty');
        }
        plain.setPixel(tx, ty, p);
      }
    }
    File(
      'assets/icons/map/parts/plain_$colour.png',
    ).writeAsBytesSync(img.encodePng(plain));
    final fp = pin.getPixel(seed % w, seed ~/ w);
    final mb = boxes[main]!;
    // One star: the bigger one, alone on its own little picture.
    final star = stars.first;
    final sb = boxes[star]!;
    final cut = img.Image(
      width: sb[2] - sb[0] + 5,
      height: sb[3] - sb[1] + 5,
      numChannels: 4,
    );
    for (var y = 0; y < cut.height; y++) {
      for (var x = 0; x < cut.width; x++) {
        final sx = sb[0] - 2 + x, sy = sb[1] - 2 + y;
        if (sx < 0 || sy < 0 || sx >= w || sy >= h) continue;
        var near = false;
        for (var dy = -2; dy <= 2 && !near; dy++) {
          for (var dx = -2; dx <= 2 && !near; dx++) {
            final qx = sx + dx, qy = sy + dy;
            if (qx < 0 || qy < 0 || qx >= w || qy >= h) continue;
            near = label[qy * w + qx] == star;
          }
        }
        if (near) cut.setPixel(x, y, pin.getPixel(sx, sy));
      }
    }
    File(
      'assets/icons/map/parts/star_$colour.png',
    ).writeAsBytesSync(img.encodePng(cut));
    stdout.writeln(
      '$colour ${w}x$h stars ${[for (final s in stars) boxes[s]]} '
      'face ($fx, $fy) r $fr white ${fp.r},${fp.g},${fp.b} '
      'hands x ${hl + sx0}..${hr + sx0} y ${ht + sy0}..${hb + sy0} '
      'bottom ${mb[3] + sy0} top ${mb[1] + sy0} '
      'star ${cut.width}x${cut.height}',
    );
  }
}
