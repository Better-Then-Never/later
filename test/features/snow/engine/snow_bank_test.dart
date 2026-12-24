// The snow on one bar and the fingers on the screen: each sweeps where it
// passes itself, and nowhere else.
import 'dart:ui';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:later/features/snow/engine/snow_bank.dart';
import 'package:later/features/snow/engine/snow_tilt.dart';

import '../snow_test_kit.dart';
import 'sprite_reader.dart';

/// Where the bar's top left corner is on the screen.
const _bar = Offset(16, 700);

class _Tilt extends SnowTilt {
  @override
  double pull = 0;
}

SnowBank _bank({Offset? Function(Offset onScreen)? toBar, SnowTilt? tilt}) {
  final bank = SnowBank(
    tilt: tilt ?? SnowTilt(),
    toBar: toBar ?? (onScreen) => onScreen - _bar,
    snowedFor: 60,
  );
  bank.drift.resize(380, 30);
  bank.crumbs.resize(const Size(380, 68), pixelRatio: 1);
  addTearDown(bank.dispose);
  return bank;
}

PointerDownEvent _down(int pointer, double x, double y) =>
    PointerDownEvent(pointer: pointer, position: _bar + Offset(x, y));

PointerMoveEvent _move(int pointer, double x, double y, {int at = 0}) =>
    PointerMoveEvent(
      pointer: pointer,
      position: _bar + Offset(x, y),
      timeStamp: Duration(milliseconds: at),
    );

void main() {
  bool isSwept(SnowBank bank, double x) =>
      bank.drift.heights[(x / bank.drift.spacing).round()] < 1;

  test('a finger sweeps along its way, not only where it is reported', () {
    final bank = _bank();
    expect(bank.touch(_down(1, 100, -8)), isTrue);
    expect(bank.touch(_move(1, 280, -8)), isTrue);
    for (final x in [100.0, 190.0, 280.0]) {
      expect(isSwept(bank, x), isTrue, reason: 'at $x');
    }
    expect(isSwept(bank, 40), isFalse);
    expect(isSwept(bank, 340), isFalse);
  });

  test('two fingers leave alone what lies between them', () {
    final bank = _bank();
    bank
      ..touch(_down(1, 60, -8))
      ..touch(_down(2, 320, -8))
      ..touch(_move(1, 70, -8))
      ..touch(_move(2, 310, -8));
    expect(isSwept(bank, 60), isTrue);
    expect(isSwept(bank, 320), isTrue);
    expect(isSwept(bank, 190), isFalse);
  });

  test('a finger may come from anywhere on the screen', () {
    final bank = _bank();
    expect(bank.touch(_down(1, 190, -400)), isFalse);
    expect(bank.touch(_move(1, 190, -200)), isFalse);
    expect(bank.touch(_move(1, 190, -8)), isTrue);
    expect(isSwept(bank, 190), isTrue);
    expect(isSwept(bank, 100), isFalse);
  });

  for (final (how, lift) in <(String, PointerEvent)>[
    ('lifted', const PointerUpEvent(pointer: 1)),
    ('taken away', const PointerCancelEvent(pointer: 1)),
  ]) {
    test('a finger that was $how begins anew', () {
      final bank = _bank();
      bank.touch(_down(1, 60, -8));
      expect(bank.touch(lift), isFalse);
      // A move whose start nobody saw: only this place counts.
      expect(bank.touch(_move(1, 320, -8)), isTrue);
      expect(isSwept(bank, 320), isTrue);
      expect(isSwept(bank, 190), isFalse);
    });
  }

  test('a quick finger throws the crumbs its way', () {
    /// How far the crumbs get to the right on average, in a quarter second.
    double flight({required double from, required double to}) {
      final bank = _bank();
      bank
        ..touch(_down(1, from, -8))
        ..touch(_move(1, to, -8, at: 100))
        ..step(0);
      final sprites = bank.crumbs.sprites;
      final flying = [
        for (var i = 0; i < sprites.count; i++)
          if (sprites.scale(i) > 0) i,
      ];
      expect(flying, isNotEmpty);
      double place() =>
          flying.fold(0.0, (sum, i) => sum + sprites.middle(i).dx) /
          flying.length;
      final before = place();
      bank.step(0.25);
      return place() - before;
    }

    expect(flight(from: 80, to: 300), greaterThan(8));
    expect(flight(from: 300, to: 80), lessThan(-8));
  });

  test('covered snow lies still and no finger reaches it', () {
    final bank = _bank()..isCovered = true;
    final before = snowIn(bank.drift);
    expect(bank.touch(_down(1, 60, -8)), isFalse);
    expect(bank.touch(_move(1, 320, -8)), isFalse);
    expect(snowIn(bank.drift), before);
    expect(bank.step(1), double.infinity);

    // Uncovered under a finger that goes on: its way until now is over.
    bank.isCovered = false;
    expect(bank.touch(_move(1, 300, -8)), isTrue);
    expect(isSwept(bank, 300), isTrue);
    expect(isSwept(bank, 190), isFalse);
  });

  test('a cover forgets where the fingers were', () {
    final bank = _bank()..touch(_down(1, 60, -8));
    bank
      ..isCovered = true
      ..isCovered = false
      ..touch(_move(1, 320, -8));
    expect(isSwept(bank, 190), isFalse);
  });

  test('it claims a place on the screen, unless it is covered or gone', () {
    var isLaidOut = true;
    final bank = _bank(toBar: (place) => isLaidOut ? place - _bar : null);
    final place = _bar + const Offset(190, -5);
    expect(bank.claims(place), isTrue);
    expect(bank.claims(place - const Offset(0, 40)), isFalse);
    bank.isCovered = true;
    expect(bank.claims(place), isFalse);
    bank.isCovered = false;
    isLaidOut = false;
    expect(bank.claims(place), isFalse);
  });

  for (final scale in [1.0, 1.12]) {
    test('it leaves the strip for the back swipe alone, at scale $scale', () {
      final bank = _bank(toBar: (place) => place / scale - _bar);
      bool claims(double x) =>
          bank.claims(Offset(x, _bar.dy + 5) * scale, backSwipe: 24);
      expect(bank.claims(Offset(23, _bar.dy + 5) * scale), isTrue);
      expect(claims(23), isFalse);
      expect(claims(25), isTrue);
    });
  }

  test('it claims nothing while the phone leans and the snow slides off', () {
    final tilt = _Tilt();
    final bank = _bank(tilt: tilt);
    final place = _bar + const Offset(190, -5);
    for (final side in [0.7, -0.7]) {
      tilt.pull = side;
      expect(bank.claims(place), isFalse);
      for (var i = 0; i < 120; i++) {
        bank.step(1 / 60);
      }
      expect(snowIn(bank.drift), 0);
      expect(bank.claims(place), isFalse);
      // Upright again, bare as it is: from now on snow grows back.
      tilt.pull = 0;
      expect(bank.claims(place), isTrue);
    }
  });

  test('covered snow does not grow, but crumbs in the air still land', () {
    final bank = _bank()..touch(_down(1, 190, -8));
    final swept = snowIn(bank.drift);
    bank.isCovered = true;
    expect(bank.crumbs.areFlying, isTrue);
    for (var i = 0; i < 100; i++) {
      bank.step(0.05);
    }
    expect(bank.crumbs.areFlying, isFalse);
    expect(snowIn(bank.drift), swept);

    bank.isCovered = false;
    for (var i = 0; i < 100; i++) {
      bank.step(0.05);
    }
    expect(snowIn(bank.drift), greaterThan(swept));
  });

  test('a mouse passing over it and a bar that is nowhere change nothing', () {
    final bank = _bank();
    final before = snowIn(bank.drift);
    expect(
      bank.touch(PointerHoverEvent(position: _bar + const Offset(190, -8))),
      isFalse,
    );
    expect(snowIn(bank.drift), before);
    expect(_bank(toBar: (_) => null).touch(_down(1, 190, -8)), isFalse);
  });
}
