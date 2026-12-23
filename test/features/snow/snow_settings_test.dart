// What the user chose for the snow: the defaults, that a choice outlives the
// app, and that a value nobody knows any more does no harm.
import 'package:flutter_test/flutter_test.dart';
import 'package:later/data/services/preferences_store.dart';
import 'package:later/features/snow/snow_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late PreferencesStore prefs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = PreferencesStore();
    await prefs.init();
  });

  /// All the choices, as the app finds them when it starts again.
  (bool, SnowAmount, SnowSpeed, bool, bool) nextTime() {
    final settings = SnowSettings(prefs);
    return (
      settings.enabled,
      settings.amount,
      settings.speed,
      settings.drifts,
      settings.reactsToMovement,
    );
  }

  test('snow is on by default, following the phone is not', () {
    final settings = SnowSettings(prefs);
    expect(settings.enabled, isTrue);
    expect(settings.amount, SnowAmount.auto);
    expect(settings.speed, SnowSpeed.normal);
    expect(settings.drifts, isTrue);
    expect(settings.reactsToMovement, isFalse);
  });

  test('every choice is told at once and still there next time', () async {
    final settings = SnowSettings(prefs);
    var told = 0;
    settings.addListener(() => told++);

    // One at a time: none may be saved in the place of another.
    await settings.setDrifts(false);
    expect(nextTime(), (true, SnowAmount.auto, SnowSpeed.normal, false, false));
    await settings.setReactsToMovement(true);
    expect(nextTime(), (true, SnowAmount.auto, SnowSpeed.normal, false, true));
    await settings.setSpeed(SnowSpeed.calm);
    expect(nextTime(), (true, SnowAmount.auto, SnowSpeed.calm, false, true));
    await settings.setAmount(SnowAmount.heavy);
    expect(nextTime(), (true, SnowAmount.heavy, SnowSpeed.calm, false, true));
    await settings.setEnabled(false);
    expect(nextTime(), (false, SnowAmount.heavy, SnowSpeed.calm, false, true));
    expect(told, 5);

    // The same choice again is no news.
    await settings.setAmount(SnowAmount.heavy);
    expect(told, 5);
  });

  test('a stored value nobody knows counts as the default', () async {
    for (final key in const [
      'snow_enabled',
      'snow_amount',
      'snow_speed',
      'snow_drifts',
      'snow_movement',
    ]) {
      await prefs.setDeviceString(key, 'blizzard');
    }
    final settings = SnowSettings(prefs);
    expect(settings.enabled, isTrue);
    expect(settings.amount, SnowAmount.auto);
    expect(settings.speed, SnowSpeed.normal);
    expect(settings.drifts, isTrue);
    expect(settings.reactsToMovement, isFalse);
  });

  test('the season is asked anew each time', () {
    var now = DateTime(2027, 2, 28);
    final settings = SnowSettings(prefs, now: () => now);
    expect(settings.inSeason, isTrue);
    now = DateTime(2027, 3, 1);
    expect(settings.inSeason, isFalse);
  });
}
