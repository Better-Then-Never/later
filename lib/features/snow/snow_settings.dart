import 'package:flutter/foundation.dart';

import '../../data/services/preferences_store.dart';
import 'snow_season.dart';

/// How much snow falls (Settings > Snow).
enum SnowAmount {
  /// As much as this phone draws in time (`SnowQuality` finds out).
  auto(null),
  light(15),
  normal(28),
  heavy(80);

  const SnowAmount(this.flakes);

  /// Flakes in the air on a phone-sized screen; null: not decided here.
  final int? flakes;

  static SnowAmount parse(String? value) =>
      values.firstWhere((v) => v.name == value, orElse: () => auto);
}

/// How fast the flakes fall (Settings > Snow).
enum SnowSpeed {
  calm(0.6),
  normal(1),
  brisk(1.7);

  const SnowSpeed(this.factor);

  /// How many times as fast as normal.
  final double factor;

  static SnowSpeed parse(String? value) =>
      values.firstWhere((v) => v.name == value, orElse: () => normal);
}

/// What the user chose for the snow on this phone. Saved on change and read
/// back once, when created: the preferences are loaded before the first
/// frame.
class SnowSettings extends ChangeNotifier {
  SnowSettings(this._prefs, {DateTime Function() now = DateTime.now})
    : _now = now,
      _enabled = _prefs.deviceStringSync(_enabledKey) != 'false',
      _amount = SnowAmount.parse(_prefs.deviceStringSync(_amountKey)),
      _speed = SnowSpeed.parse(_prefs.deviceStringSync(_speedKey)),
      _drifts = _prefs.deviceStringSync(_driftsKey) != 'false',
      _reactsToMovement = _prefs.deviceStringSync(_movementKey) != 'false';

  final PreferencesStore _prefs;
  final DateTime Function() _now;

  static const _enabledKey = 'snow_enabled';
  static const _amountKey = 'snow_amount';
  static const _speedKey = 'snow_speed';
  static const _driftsKey = 'snow_drifts';
  static const _movementKey = 'snow_movement';

  bool _enabled;
  SnowAmount _amount;
  SnowSpeed _speed;
  bool _drifts;
  bool _reactsToMovement;

  bool get enabled => _enabled;
  SnowAmount get amount => _amount;
  SnowSpeed get speed => _speed;

  /// Snow piles up on the navbar and the chat's text field.
  bool get drifts => _drifts;

  /// The snow follows the phone's tilt.
  bool get reactsToMovement => _reactsToMovement;

  /// Whether it is winter now. Nobody is told when that changes: ask again
  /// when the app comes back to the foreground.
  bool get inSeason => isSnowSeason(_now());

  Future<void> setEnabled(bool value) async {
    if (value == _enabled) return;
    _enabled = value;
    notifyListeners();
    await _prefs.setDeviceString(_enabledKey, '$value');
  }

  Future<void> setAmount(SnowAmount value) async {
    if (value == _amount) return;
    _amount = value;
    notifyListeners();
    await _prefs.setDeviceString(_amountKey, value.name);
  }

  Future<void> setSpeed(SnowSpeed value) async {
    if (value == _speed) return;
    _speed = value;
    notifyListeners();
    await _prefs.setDeviceString(_speedKey, value.name);
  }

  Future<void> setDrifts(bool value) async {
    if (value == _drifts) return;
    _drifts = value;
    notifyListeners();
    await _prefs.setDeviceString(_driftsKey, '$value');
  }

  Future<void> setReactsToMovement(bool value) async {
    if (value == _reactsToMovement) return;
    _reactsToMovement = value;
    notifyListeners();
    await _prefs.setDeviceString(_movementKey, '$value');
  }
}
