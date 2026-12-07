import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../data/models/geo_position.dart';
import '../../../data/services/geocoding_service.dart';
import '../../../data/services/preferences_store.dart';

/// The names of the places of "My capsules" (a street, a district), asked
/// from the phone's geocoder one at a time and remembered on this phone,
/// so each spot is asked once. Capsules store only their town; this fills
/// in the rest for old and new ones alike, with nothing sent anywhere but
/// to the geocoder the app already uses.
class PlaceNames extends ChangeNotifier {
  PlaceNames(this._geocoding, this._prefs) {
    final saved = _prefs.deviceStringSync(_setting);
    if (saved != null) {
      try {
        (jsonDecode(saved) as Map<String, dynamic>).forEach(
          (key, value) => _names[key] = value as String,
        );
      } on Object {
        // An unreadable list is asked again.
      }
    }
  }

  static const _setting = 'history_place_names';

  /// Between two questions to the geocoder (it is rate-limited).
  static const _pause = Duration(milliseconds: 350);

  final GeocodingService _geocoding;
  final PreferencesStore _prefs;

  /// By spot; an empty name: the phone has none for it.
  final Map<String, String> _names = {};
  final List<GeoPosition> _queue = [];
  final Set<String> _asked = {};
  bool _working = false;
  bool _disposed = false;

  /// ~100 m cells, as the geocoder's own cache.
  static String _key(GeoPosition p) =>
      '${p.latitude.toStringAsFixed(3)},${p.longitude.toStringAsFixed(3)}';

  /// The name of the place at [center]: null while unknown, empty when the
  /// phone has none.
  String? nameOf(GeoPosition center) => _names[_key(center)];

  /// Asks for the names of [centers] that are not known yet (once per run
  /// for those the geocoder failed on, e.g. offline).
  void want(Iterable<GeoPosition> centers) {
    for (final center in centers) {
      final key = _key(center);
      if (_names.containsKey(key) || !_asked.add(key)) continue;
      _queue.add(center);
    }
    if (!_working && _queue.isNotEmpty) unawaited(_work());
  }

  Future<void> _work() async {
    _working = true;
    var learned = 0;
    while (_queue.isNotEmpty && !_disposed) {
      final center = _queue.removeAt(0);
      final place = await _geocoding.place(center);
      if (_disposed) break;
      if (place != null) {
        _names[_key(center)] = place.detail ?? '';
        learned++;
        // The list fills in a few places at a time, not one by one.
        if (learned % 5 == 0 || _queue.isEmpty) {
          notifyListeners();
          unawaited(_save());
        }
      }
      await Future<void>.delayed(_pause);
    }
    _working = false;
    if (learned % 5 != 0 && !_disposed) {
      notifyListeners();
      unawaited(_save());
    }
  }

  Future<void> _save() => _prefs.setDeviceString(_setting, jsonEncode(_names));

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
