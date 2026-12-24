import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../../../app/router/app_page_route.dart';
import '../engine/snow_weather.dart';

/// Keeps a sweep to the snow: a sideways drag that starts where snow lies, or
/// grows back, must not also swipe the row or the tab behind it.
///
/// The sweeping is not done here: [SnowWeather] follows every finger. It
/// cannot claim one though, as it only hears of a move after all recognizers.
/// So this lies on top of the app, unseen, and enters such a drag into the
/// gesture arena before anything of the page. Everything else goes to the page
/// as if this was not there: taps, long presses, drags up or down, and drags
/// from beside the snow or from the screen's left edge, which go back. So does
/// a pinch with one finger on the snow and one beside it: a map that got only
/// the other finger could not zoom.
class SnowGrip extends LeafRenderObjectWidget {
  const SnowGrip({super.key, required this.weather});

  final SnowWeather weather;

  @override
  RenderSnowGrip createRenderObject(BuildContext context) =>
      RenderSnowGrip(weather)..settings = _settings(context);

  @override
  void updateRenderObject(BuildContext context, RenderSnowGrip renderObject) =>
      renderObject
        ..weather = weather
        ..settings = _settings(context);

  /// How far a finger moves before it is a drag, on this phone. Without it the
  /// page would know sooner.
  static DeviceGestureSettings? _settings(BuildContext context) =>
      MediaQuery.maybeGestureSettingsOf(context);
}

class RenderSnowGrip extends RenderBox {
  RenderSnowGrip(this.weather);

  SnowWeather weather;

  late final _drag = _SidewaysDrag(debugOwner: this)
    // It has to want something to take part.
    ..onStart = (_) {};

  /// The fingers on the screen that the page got as they came down: with one
  /// of them there, another one on the snow is no sweep.
  final _onPage = <int>{};

  set settings(DeviceGestureSettings? value) => _drag.gestureSettings = value;

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  /// Hears of the touch without keeping it from what lies below. Where the
  /// snow lies is asked in [handleEvent]: a mistake there is reported, one
  /// here would cost the app the touch.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (weather.watchesFingers) result.add(BoxHitTestEntry(this, position));
    return false;
  }

  @override
  void handleEvent(PointerEvent event, BoxHitTestEntry entry) {
    if (event is PointerDownEvent) {
      if (_onPage.isEmpty && _isSweep(event.position)) {
        _drag.addPointer(event);
      } else {
        _onPage.add(event.pointer);
        _drag.letGo();
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      _onPage.remove(event.pointer);
    }
  }

  /// Whether a sideways drag from there is one. Where a page is swiped back
  /// it is not, snow or no snow: there may be no other way back.
  bool _isSweep(Offset place) =>
      weather.claims(place, backSwipe: AppPageRoute.backSwipeEdge);

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }
}

/// A horizontal drag that gives up once a finger goes up or down instead. The
/// usual one waits until the finger lifts, and so would the map: it gets a
/// touch only when nobody else wants it any more.
class _SidewaysDrag extends HorizontalDragGestureRecognizer {
  _SidewaysDrag({super.debugOwner});

  /// Where the fingers came down that may still go either way.
  final _undecided = <int, Offset>{};

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    _undecided[event.pointer] = event.position;
  }

  @override
  void handleEvent(PointerEvent event) {
    final start = _undecided[event.pointer];
    if (start != null && event is PointerMoveEvent) {
      final way = event.position - start;
      if (way.dy.abs() > way.dx.abs() &&
          way.dy.abs() > computeHitSlop(event.kind, gestureSettings)) {
        letGo();
        return;
      }
    }
    super.handleEvent(event);
  }

  /// Leaves the fingers to the page that are not sweeping yet.
  void letGo() {
    for (final pointer in [..._undecided.keys]) {
      resolvePointer(pointer, GestureDisposition.rejected);
    }
  }

  @override
  void acceptGesture(int pointer) {
    _undecided.remove(pointer);
    super.acceptGesture(pointer);
  }

  @override
  void rejectGesture(int pointer) {
    _undecided.remove(pointer);
    super.rejectGesture(pointer);
  }
}
