/// Winter snow: flakes fall over the whole app and pile up on its bars, where
/// a finger sweeps them off. Other code imports only this file.
///
/// **Using it**
/// * [SnowHost] goes around the whole app, once (`later_app.dart`). It snows
///   in winter, unless the user switched it off or reduced motion.
/// * [SnowLedge] goes around a bar that snow should pile up on:
///   `SnowLedge(radius: 30, child: bar)`, or on a round button. The bar looks
///   and works as before.
/// * [SnowPause] goes around a page without any snow, such as the camera.
/// * [SnowSettings] is what the user chose (Settings > Snow).
///
/// **What is where**
/// * `engine/` moves the snow and knows no widgets. `SnowWeather` starts and
///   stops everything. It owns the `SnowClock`, the `FlakeField`, the
///   `SnowTilt`, the `SnowQuality` and one `SnowBank` for every bar, which is
///   a `SnowDrift` and its `SnowCrumbs`.
/// * `painting/` draws what the engine moved. `SnowPictures` are drawn once,
///   the painters stamp them.
/// * `widgets/` connects both with the app. `SnowGrip` keeps a sweep from
///   swiping the page as well; no other touch is ever taken.
///
/// **How a frame happens**
/// The clock sleeps on a timer and then asks for one frame. In it every part
/// moves on by one step and notifies its painter, which repaints a layer of
/// its own: nothing is built or laid out, and nothing of the app is painted
/// again. Once all parts are at rest the clock stops, until something wakes
/// it: a finger, a leaning phone, a changed setting, another bar.
///
/// **Tuning the look**
/// * How much falls: `SnowAmount`, and `SnowLevel` for Auto. How it falls:
///   `FlakeField`.
/// * How high the snow lies: `SnowDrift.highest`, or less on a bar with a
///   `SnowLedge.limit`, as under an open reply in a chat. How it breaks and
///   slides: the constants next to `highest`.
/// * Colours: `AppColors.snow` and its neighbours. The shape of the flakes and
///   crumbs, and the grain: `SnowPictures`. The drift's shade and soft edge:
///   `DriftPainter`.
library;

export 'snow_settings.dart' show SnowAmount, SnowSettings, SnowSpeed;
export 'widgets/snow_host.dart' show SnowHost;
export 'widgets/snow_ledge.dart' show SnowLedge;
export 'widgets/snow_pause.dart' show SnowPause;
