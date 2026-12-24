// A phone that draws the snow late gets less of it, but not for one slow
// page, and never back and forth.
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_quality.dart';

/// A phone that draws frame after frame and reports them once a second.
class _Phone {
  _Phone(this.quality);

  final SnowQuality quality;
  int _now = 0;

  /// Draws for [seconds]; every [lateEvery]-th frame takes [late] ms on the
  /// raster thread. Returns whether the snow got less.
  bool draw(double seconds, {int late = 25, int lateEvery = 1}) {
    var isLess = false;
    for (var second = 0; second < seconds; second++) {
      final frames = [
        for (var i = 0; i < 60; i++)
          _frame(raster: i % lateEvery == 0 ? late : 5),
      ];
      isLess |= quality.judge(frames);
    }
    return isLess;
  }

  bool drawWell(double seconds) => draw(seconds, late: 5);

  /// Draws frames of [late] ms until the snow is down to [level].
  void drawDownTo(SnowLevel level, {int late = 25}) {
    for (var second = 0; quality.level != level; second++) {
      expect(second, lessThan(60), reason: '$level is never reached');
      draw(1, late: late);
    }
  }

  FrameTiming _frame({required int raster}) {
    final start = _now;
    _now += 16667;
    final built = start + 4000;
    final drawn = built + raster * 1000;
    return FrameTiming(
      vsyncStart: start,
      buildStart: start,
      buildFinish: built,
      rasterStart: built,
      rasterFinish: drawn,
      rasterFinishWallTime: drawn,
    );
  }
}

void main() {
  test('a phone that keeps up keeps the full snow', () {
    final quality = SnowQuality();
    expect(_Phone(quality).drawWell(60), isFalse);
    expect(quality.level, SnowLevel.full);
    expect(quality.level.flakes, 28);
    expect(quality.level.stepsPerSecond, 60);
  });

  test('one slow page costs nothing, however often it is opened', () {
    final quality = SnowQuality();
    final phone = _Phone(quality)..drawWell(5);
    for (var i = 0; i < 20; i++) {
      phone
        ..draw(2)
        ..drawWell(3);
    }
    expect(quality.level, SnowLevel.full);
  });

  test('frames that fill their step to the brim are in time', () {
    final quality = SnowQuality();
    _Phone(quality).draw(60, late: 17);
    expect(quality.level, SnowLevel.full);
  });

  test('a late frame now and then costs nothing', () {
    final quality = SnowQuality();
    _Phone(quality).draw(60, lateEvery: 5);
    expect(quality.level, SnowLevel.full);
  });

  test('frames that keep coming late take the snow away step by step', () {
    final quality = SnowQuality();
    final phone = _Phone(quality)..drawWell(5);
    final levels = <SnowLevel>[];
    for (var second = 0; second < 60; second++) {
      if (phone.draw(1, late: 50, lateEvery: 2)) levels.add(quality.level);
    }
    expect(levels, [SnowLevel.fewer, SnowLevel.slower, SnowLevel.driftsOnly]);
  });

  test('a phone too slow for 60 steps a second gets no flakes at 30', () {
    final quality = SnowQuality();
    final phone = _Phone(quality)..drawWell(5);
    phone.drawDownTo(SnowLevel.slower, late: 23);
    expect(phone.draw(8, late: 23), isTrue);
    expect(quality.level, SnowLevel.driftsOnly);
    expect(quality.level.flakes, 0);
  });

  test('it goes as far as it has to and never back', () {
    for (final enough in [SnowLevel.fewer, SnowLevel.slower]) {
      final quality = SnowQuality();
      final phone = _Phone(quality)..drawWell(5);
      phone
        ..drawDownTo(enough)
        // From here on it keeps up, if only just.
        ..draw(600, late: 17);
      expect(quality.level, enough);
    }
  });

  test('a slow build counts like a slow raster', () {
    final quality = SnowQuality();
    const slowBuild = 30000;
    for (var i = 0; i < 60 * 8; i++) {
      final start = i * 33333;
      quality.judge([
        FrameTiming(
          vsyncStart: start,
          buildStart: start,
          buildFinish: start + slowBuild,
          rasterStart: start + slowBuild,
          rasterFinish: start + slowBuild + 2000,
          rasterFinishWallTime: start + slowBuild + 2000,
        ),
      ]);
    }
    expect(quality.level, SnowLevel.fewer);
  });

  test('the first seconds after a start or a return do not count', () {
    final quality = SnowQuality();
    final phone = _Phone(quality);
    for (var i = 0; i < 10; i++) {
      // Three slow seconds to warm up, three more that are too few to judge.
      expect(phone.draw(6), isFalse);
      quality.restart();
    }
    expect(quality.level, SnowLevel.full);
    expect(phone.draw(8), isTrue);
  });
}
