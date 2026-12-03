import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../core/assets/app_assets.dart';
import '../../core/logging/app_logger.dart';

/// Widget tests have no sensors and no audio: the Passport is still and
/// silent there.
final bool _inTest = Platform.environment.containsKey('FLUTTER_TEST');

/// Where the Passport's foil and laminate catch the light: 0..1, 0.5 with
/// the phone held still and upright in the hand. Widgets that shine read
/// it with [of] and repaint as the phone tilts.
class PassportSheen extends InheritedNotifier<ValueListenable<double>> {
  const PassportSheen({
    super.key,
    required ValueListenable<double> sheen,
    required super.child,
  }) : super(notifier: sheen);

  /// The light's place for this build; 0.5 outside a Passport.
  static double of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<PassportSheen>()
          ?.notifier
          ?.value ??
      0.5;
}

/// Follows the phone's tilt (the accelerometer, left-right) for
/// [PassportSheen]: ±10° of tilt sweeps the light from one side to the
/// other, eased so it glides. Does nothing where there is no sensor.
class PassportTilt {
  PassportTilt({Stream<AccelerometerEvent>? events}) : _events = events;

  final Stream<AccelerometerEvent>? _events;
  final ValueNotifier<double> sheen = ValueNotifier(0.5);
  StreamSubscription<AccelerometerEvent>? _subscription;
  double _smooth = 0;

  /// Gravity along the screen's width for 10° of tilt (9.81 · sin 10°).
  static const _full = 1.7;

  void start() {
    if (_subscription != null || (_events == null && _inTest)) return;
    try {
      final events =
          _events ??
          accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval);
      _subscription = events.listen(
        _onEvent,
        // No sensor (or none in a test): the light stays where it is.
        onError: (Object _) {},
        cancelOnError: true,
      );
    } catch (e) {
      AppLogger.debug('Passport tilt unavailable: $e');
    }
  }

  void _onEvent(AccelerometerEvent event) {
    // Low-pass: the hand's tremble is not a tilt.
    _smooth += (event.x - _smooth) * 0.12;
    final next = (0.5 - _smooth / _full / 2).clamp(0.0, 1.0);
    if ((next - sheen.value).abs() > 0.004) sheen.value = next;
  }

  void dispose() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    sheen.dispose();
  }
}

/// The Passport's one sound: a rubber stamp pressed on the page. It
/// follows the phone's notification volume and silent mode, and never
/// stops other audio.
class PassportSounds {
  AudioPlayer? _player;
  bool _ready = false;

  /// Loads the sound so the first stamp lands on time.
  Future<void> prepare() async {
    if (_ready || _inTest) return;
    try {
      final player = _player = AudioPlayer();
      await player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.assistanceSonification,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {AVAudioSessionOptions.mixWithOthers},
          ),
        ),
      );
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setSource(AssetSource(AppSounds.stampThud));
      _ready = true;
    } on MissingPluginException {
      // A test, or a platform without audio: silent.
    } catch (e) {
      AppLogger.debug('Passport sound unavailable: $e');
    }
  }

  /// The stamp lands.
  Future<void> thud() async {
    try {
      if (!_ready) await prepare();
      if (!_ready) return;
      await _player?.stop();
      await _player?.resume();
    } catch (e) {
      AppLogger.debug('Passport sound failed: $e');
    }
  }

  void dispose() {
    final player = _player;
    _player = null;
    _ready = false;
    if (player != null) unawaited(player.dispose().catchError((Object _) {}));
  }
}
