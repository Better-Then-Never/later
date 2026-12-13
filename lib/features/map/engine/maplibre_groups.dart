part of '../map_page.dart';

/// A GeoJSON source's new data as a string, which MapLibre converts on a
/// worker thread. The plugin's setGeoJsonSource parses it into Java objects
/// on Android's main thread first (tens of milliseconds for a thousand
/// capsules), where the map's own animations run: it held up tap zooms and
/// the split and merge.
Future<void> _setSource(
  ml.MapLibreMapController c,
  String id,
  Map<String, dynamic> data,
) => _editSource(
  c,
  id,
  jsonEncode((data['features'] as List).isEmpty ? _nothingToDraw : data),
);

/// A source is never made or left empty: an iPhone's map does not take a
/// collection with nothing in it (the source was not made, so its layers
/// were not either: no pin, no heat, the position pin only when the
/// position was known at the start; owner, 6 Dec). In its place, one
/// thing no layer draws: a line (the heat and the symbols take points),
/// with a kind no pin or bubble has and an id nothing is posed by.
const _nothingToDraw = <String, dynamic>{
  'type': 'FeatureCollection',
  'features': [
    {
      'type': 'Feature',
      'properties': {'k': -1, 'id': '-'},
      'geometry': {
        'type': 'LineString',
        'coordinates': [
          [0, 0],
          [0, 0.0001],
        ],
      },
    },
  ],
};

/// [_nothingToDraw] as the map takes it.
const _nothingToDrawJson =
    '{"type":"FeatureCollection","features":[{"type":"Feature",'
    '"properties":{"k":-1,"id":"-"},"geometry":{"type":"LineString",'
    '"coordinates":[[0,0],[0,0.0001]]}}]}';

/// Sources the map refused new data for, each said once (on an iPhone the
/// pins and the heat never came although their layers were there; owner,
/// 6 Dec).
final _refusedSources = <String>{};

/// Gives source [id] its new [json]. The map answers whether it took it:
/// a refusal, or no answer in five seconds, is reported under the source's
/// name instead of passing unseen.
Future<void> _editSource(
  ml.MapLibreMapController c,
  String id,
  String json,
) async {
  try {
    final taken = await c
        .editGeoJsonSource(id, json)
        .timeout(const Duration(seconds: 5));
    if (!taken && _refusedSources.add(id)) {
      AppLogger.error('Map source not updated: $id (refused)');
    }
  } on Object catch (e, st) {
    if (_refusedSources.add(id)) {
      AppLogger.error('Map source not updated: $id', error: e, stackTrace: st);
    }
  }
}

/// The MapLibre map's pins and bubbles (mission 2, §2.1): grouped here
/// ([CapsuleGroups]) rather than by the map, so a bubble knows what it splits
/// into. One source ([_capsulesSource]) holds them all: those at rest and,
/// while the shown level changes, the moving ones in their pose of the
/// moment ([GroupMotion]), sent every frame. Every update is a whole picture,
/// so nothing is drawn twice or missing while pieces hand over (with a still
/// and a moving source, a landed piece was drawn twice for about 13 frames
/// and a vanished one could leave a gap: docs/map/FLASH_FIX.md). All in the
/// map's own space, so they move with it under the fingers.
class _GroupStage {
  _GroupStage({required TickerProvider vsync}) {
    _ticker = vsync.createTicker(_tick);
  }

  late final Ticker _ticker;
  final _clock = Stopwatch()..start();
  ml.MapLibreMapController? controller;
  CapsuleGroups groups = CapsuleGroups.empty;
  int? _level;
  GroupTransition _transition = GroupTransition.none;
  bool _sending = false;
  bool _dirty = false;
  int _run = 0;

  /// The data version of [groups] (MapController.capsulesVersion), and a
  /// listener told after each picture has reached the map (its number of
  /// pieces and that version): the cold start's marks.
  int? groupedVersion;
  void Function(int features, int? version)? onSent;

  /// The pictures sent, counted (each feature carries its picture's number,
  /// so the flash probe can tell a late picture from a wrong one).
  int seq = 0;

  // The camera: its zoom, middle and reach (half the screen's diagonal and a
  // margin), in world units, and how fast the zoom changes (levels a second,
  // smoothed).
  double _zoom = 0;
  double _cx = 0;
  double _cy = 0;
  double _reach = 0;
  double _speed = 0;
  int _cameraAt = -1;

  /// The area the picture at rest holds (middle and radius, world units):
  /// three times the screen's reach, sent again once the screen leaves it.
  /// While pieces move, every frame holds 1.6 times the reach around the
  /// screen of that moment.
  (double, double, double)? _cover;

  /// The posed pins (the selected one, one landing): always pins of their
  /// own, even where the level holds them in a bubble (they grow and float:
  /// [_MapLibreMapViewState._sendPose]).
  List<GroupNode> _posed = const [];

  /// What the source holds now, and the last pictures sent by their number
  /// (for the flash probe only).
  final sent = <String, _Sent>{};
  final sentBySeq = <int, Map<String, _Sent>>{};

  /// The level whose pins and bubbles are shown (null before the first
  /// capsules).
  int? get level => _level;

  // ------------------------------------------------------- life (M-06)

  /// Pieces grow in when the map is first uncovered, from the middle out in
  /// rings, and later when a capsule arrives; a capsule gone shrinks away.
  /// Each piece carries when that began ('a', 'g', on [now]'s clock) and the
  /// layers scale it by the clock the view sends them every frame
  /// ([_MapLibreMapViewState._lifeScale]): no picture is sent for it.
  static const ringSpread = 150;
  static final growMs = AppMotion.standard.inMilliseconds;
  static final shrinkMs = AppMotion.fast.inMilliseconds;

  /// "Not yet": a piece's 'a' until the reveal.
  static const _later = 1000000000000000;

  /// Until [reveal]: every piece hidden (the map is still covered, or not
  /// every capsule has arrived), so nothing is seen arriving in steps.
  bool hidden = true;
  final _appear = <String, int>{};
  final _gone = <String, (GroupNode, int)>{};
  int _lifeEnd = 0;

  /// The view runs the layers' clock while pieces grow or shrink.
  VoidCallback? onLife;

  /// The clock 'a' and 'g' are on.
  int get now => _now;
  bool get living => _now < _lifeEnd;

  /// Everything shown appears: growing in from the middle out, or at once
  /// ([instant]: reduced motion).
  void reveal({required bool instant}) {
    if (!hidden) return;
    hidden = false;
    final level = _level;
    if (!instant && level != null) {
      final start = _now;
      final reach = _reach > 0 ? _reach : 1;
      for (final n in groups.at(level)) {
        final dx = n.x - _cx, dy = n.y - _cy;
        final ring = (math.sqrt(dx * dx + dy * dy) / reach).clamp(0.0, 1.0);
        _appear[n.id] = start + (ring * ringSpread).round();
      }
      _lifeEnd = start + ringSpread + growMs;
      onLife?.call();
    }
    _send();
  }

  /// A capsule arrived or went after the reveal: only those pieces grow in
  /// or shrink away; the rest stays as it is.
  void _diff(CapsuleGroups before, int level) {
    final (:added, :gone) = CapsuleGroups.changes(before, groups, level);
    if (added.isEmpty && gone.isEmpty) return;
    final start = _now;
    for (final id in added) {
      _appear[id] = start;
    }
    for (final MapEntry(key: id, value: n) in gone.entries) {
      _gone[id] = (n, start);
    }
    _lifeEnd = math.max(_lifeEnd, start + math.max(growMs, shrinkMs));
    onLife?.call();
  }

  /// The pieces have grown and shrunk: sent once more without them.
  void lifeDone() {
    final now = _now;
    _appear.removeWhere((_, at) => now - at >= growMs);
    _gone.removeWhere((_, entry) => now - entry.$2 >= shrinkMs);
    _send();
  }

  /// A split or merge is under way.
  bool get animating => _ticker.isActive;

  int get _now => _clock.elapsedMilliseconds;

  void dispose() => _ticker.dispose();

  /// A shown pin or bubble by its feature id.
  GroupNode? node(String id) {
    final level = _level;
    if (level == null) return null;
    for (final n in groups.at(level)) {
      if (n.id == id) return n;
    }
    return null;
  }

  /// The capsules whose pins are posed (selected, landing).
  set posed(Iterable<Capsule> capsules) {
    final next = [
      for (final c in capsules)
        if (c.location case final at?)
          GroupNode.pin(
            GroupPoint(c.id, at.latitude, at.longitude, c.color.name),
          ),
    ];
    // Only those their level does not show as pins change the picture.
    final level = _level;
    final shownPins = level == null
        ? const <String>{}
        : {
            for (final n in groups.at(level))
              if (!n.isBubble) n.id,
          };
    final before = {
      for (final n in _posed)
        if (!shownPins.contains(n.id)) n.id,
    };
    _posed = next;
    final after = {
      for (final n in next)
        if (!shownPins.contains(n.id)) n.id,
    };
    if (before.length != after.length || !before.containsAll(after)) _send();
  }

  /// New capsules (or a filter): grouped off Flutter's UI thread; the
  /// picture follows, nothing flies.
  Future<void> setCapsules(
    Iterable<Capsule> capsules, {
    int? version,
    bool animate = true,
  }) async {
    final run = ++_run;
    final points = [
      for (final c in capsules)
        if (c.location case final at?)
          GroupPoint(c.id, at.latitude, at.longitude, c.color.name),
    ];
    final watch = Stopwatch()..start();
    final built = await compute(CapsuleGroups.build, points);
    MapStats.instance.clustered(watch.elapsedMicroseconds);
    if (run != _run) return;
    final before = groups;
    groups = built;
    groupedVersion = version;
    _level ??= CapsuleGroups.levelFor(_zoom);
    if (!hidden && animate) _diff(before, _level!);
    restart();
  }

  /// Everything as it should stand now, no flight (a new style, new data).
  void restart() {
    _ticker.stop();
    _transition = GroupTransition.none;
    _send();
  }

  /// The camera moved ([reachDp]: half the screen's diagonal). When the
  /// shown level changes, the bubbles split or merge, those on screen moving
  /// from the middle out, quicker the faster the zoom changes; without
  /// [animate], at once. At rest, when the screen leaves the picture's area,
  /// the area follows.
  void camera(
    ml.CameraPosition camera, {
    required double reachDp,
    required bool animate,
  }) {
    final now = _now;
    final zoom = camera.zoom;
    final zoomingIn = zoom > _zoom;
    final dt = now - _cameraAt;
    if (_cameraAt >= 0 && dt > 0 && dt < 250) {
      final instant = (zoom - _zoom).abs() * 1000 / dt;
      _speed = _speed * 0.6 + instant * 0.4;
    } else {
      _speed = 0;
    }
    _cameraAt = now;
    _zoom = zoom;
    _cx = GroupNode.worldX(camera.target.longitude);
    _cy = GroupNode.worldY(camera.target.latitude);
    _reach = (reachDp + 60) / (CapsuleGroups.worldDp * math.pow(2, zoom));
    final shown = _level;
    if (shown == null) return;
    if (_changeLevel(shown, zoom, animate, zoomingIn: zoomingIn)) return;
    if (!_ticker.isActive && _leftCover()) _send();
  }

  bool _leftCover() {
    final cover = _cover;
    if (cover == null) return true;
    final (x, y, r) = cover;
    final dx = _cx - x, dy = _cy - y;
    return math.sqrt(dx * dx + dy * dy) + _reach > r;
  }

  bool _onScreen(GroupNode n) {
    final dx = n.x - _cx, dy = n.y - _cy;
    return dx * dx + dy * dy <= _reach * _reach;
  }

  /// Whether the shown level changed (and the change began).
  bool _changeLevel(
    int shown,
    double zoom,
    bool animate, {
    bool zoomingIn = false,
  }) {
    // A little stickiness, so a pinch resting on a boundary does not flap.
    const sticky = 0.08;
    var next = CapsuleGroups.levelFor(zoom);
    // Out of the heat the bubbles come at the first level shown whole
    // ([firstShown]): switched while still unseen (zoom just under the
    // markers' band), so a whole city of bubbles never splits half seen at
    // 11.5 (157 pieces at once froze the map for a few frames). Zooming
    // out they still gather into their parents there, while they fade.
    if (zoomingIn &&
        next < firstShown &&
        zoom >= MapZoomVisuals.markersFrom - 0.03) {
      next = firstShown;
    }
    if (next > shown && CapsuleGroups.levelFor(zoom - sticky) <= shown) {
      next = shown;
    }
    if (next < shown && CapsuleGroups.levelFor(zoom + sticky) >= shown) {
      next = shown;
    }
    if (next == shown) return false;
    _level = next;
    // Nothing to see moving while the markers are still (almost) see-through
    // at this zoom: coming out of the heat they simply grow in. A whole city
    // of pieces flying at once (300 with 2,205 capsules) held Android's main
    // thread, and the motion stalled, then jumped (FLASH_FIX.md).
    if (!animate || MapZoomVisuals.markerOpacity(zoom) < 0.1) {
      restart();
      return true;
    }
    _transition = GroupMotion.plan(
      groups,
      from: shown,
      to: next,
      now: _now,
      onScreen: _onScreen,
      centre: (_cx, _cy),
      zoomSpeed: _speed,
      previous: _ticker.isActive ? _transition : null,
    );
    if (MapStats.flashProbe || MapStats.trace) {
      debugPrint(
        'MAPPLAN $_now $shown->$next speed ${_speed.toStringAsFixed(1)} '
        'flights ${_transition.flights.length}',
      );
    }
    if (_transition.isEmpty) {
      restart();
      return true;
    }
    if (!_ticker.isActive) unawaited(_ticker.start());
    _send();
    return true;
  }

  void _tick(Duration _) {
    if (_now >= _transition.end) {
      // Landed: the picture at rest, in the same update as the last frame.
      _ticker.stop();
      _transition = GroupTransition.none;
    }
    _send();
  }

  /// The level the bubbles come out of the heat at.
  static const firstShown = 12;

  /// Sends the picture of now; while one is on its way, the newest is sent
  /// once it has gone (never two in flight, never a frame lost at the end).
  void _send() {
    if (_sending) {
      _dirty = true;
      return;
    }
    unawaited(_sendLoop());
  }

  Future<void> _sendLoop() async {
    final c = controller;
    if (c == null || _level == null) return;
    _sending = true;
    try {
      do {
        _dirty = false;
        seq++;
        final picture = _picture();
        final watch = Stopwatch()..start();
        await _setSource(c, _capsulesSource, picture);
        onSent?.call((picture['features'] as List).length, groupedVersion);
        if (MapStats.trace) {
          debugPrint(
            'MAPSEND $_now features '
            '${(picture['features'] as List).length} '
            '${watch.elapsedMilliseconds}ms',
          );
        }
      } while (_dirty);
    } finally {
      _sending = false;
    }
  }

  /// The one capsule of [bubble] that is not posed, as a pin; null when
  /// there is none. Remembered per bubble and selection.
  GroupNode? _onlyOther(GroupNode bubble, Set<String> posedIds) {
    final key = '${bubble.id} ${posedIds.join(' ')}';
    if (!identical(_onlyOf, groups) || _only.length > 64) {
      _onlyOf = groups;
      _only.clear();
    }
    if (_only.containsKey(key)) return _only[key];
    const finest = CapsuleGroups.maxLevel + 1;
    GroupNode? found;
    search:
    for (final n in groups.at(finest)) {
      if (posedIds.contains(n.id) || n.isBubble) continue;
      for (var l = CapsuleGroups.minLevel; l < finest; l++) {
        if (groups.ancestor(n, finest, l).id == bubble.id) {
          found = n;
          break search;
        }
      }
    }
    return _only[key] = found;
  }

  CapsuleGroups? _onlyOf;
  final _only = <String, GroupNode?>{};

  Map<String, dynamic> _picture() {
    final level = _level!;
    final transition = _transition;
    final moving = transition.moving;
    final resting = transition.isEmpty;
    // While pieces move, only the screen and a margin: every frame is sent
    // through Android's main thread, which also moves the map (409 pieces
    // took up to 38 ms and froze it for a few frames).
    final (x, y, r) = (_cx, _cy, _reach * (resting ? 3 : 1.15));
    if (resting) _cover = (x, y, r);
    bool near(GroupNode n) {
      final dx = n.x - x, dy = n.y - y;
      return dx * dx + dy * dy <= r * r;
    }

    const probe = MapStats.flashProbe;
    if (probe) sent.clear();
    final features = <Map<String, dynamic>>[];
    final ids = <String>{};
    final now = _now;
    void add(
      GroupNode n,
      double px,
      double py, {
      int? count,
      double scale = 1,
      double opacity = 1,
      int? gone,
    }) {
      if (!ids.add(n.id)) return;
      final appear = hidden ? _later : _appear[n.id];
      final feature = _feature(
        n,
        px,
        py,
        count: count,
        scale: scale,
        appear: appear != null && now - appear < growMs ? appear : null,
        gone: gone,
        fan: n.isBubble ? null : groups.fanOf(n.id),
      );
      if (probe) feature['properties']['seq'] = seq;
      features.add(feature);
      if (probe) sent[n.id] = (x: px, y: py, opacity: opacity, scale: scale);
    }

    // A posed pin stands on its own, so the bubble that holds it at this
    // level is drawn without it: one less in its number, or, with one
    // capsule left, that capsule's pin (owner, 13 Dec: a selected pin stood
    // beside a "2" that counted it).
    final posedIds = {for (final n in _posed) n.id};
    // At every level: while the level changes, the bubbles of the one
    // before are still drawn, opening or closing.
    const finest = CapsuleGroups.maxLevel + 1;
    final out = <String, int>{};
    for (final n in _posed) {
      final holders = <String>{};
      for (var l = CapsuleGroups.minLevel; l < finest; l++) {
        final holder = groups.ancestor(n, finest, l);
        if (holder.isBubble) holders.add(holder.id);
      }
      for (final id in holders) {
        out[id] = (out[id] ?? 0) + 1;
      }
    }
    // The capsules that stand as pins in place of such a bubble: they do
    // not fly into it or out of it.
    final stay = <String, GroupNode>{};
    if (out.isNotEmpty) {
      for (final n in [
        for (final f in transition.flights) f.node,
        ...groups.at(level),
      ]) {
        final less = n.isBubble ? out[n.id] : null;
        if (less == null || n.count - less != 1) continue;
        final only = _onlyOther(n, posedIds);
        if (only != null) stay[only.id] = only;
      }
    }
    void addHeld(
      GroupNode n,
      double px,
      double py, {
      int? count,
      double scale = 1,
      double opacity = 1,
    }) {
      if (!n.isBubble) {
        if (stay.containsKey(n.id)) return add(n, n.x, n.y);
        return add(n, px, py, count: count, scale: scale, opacity: opacity);
      }
      final less = out[n.id];
      if (less == null) {
        return add(n, px, py, count: count, scale: scale, opacity: opacity);
      }
      final left = (count ?? n.count) - less;
      if (left <= 0) return;
      if (left > 1 || n.count - less > 1) {
        return add(
          n,
          px,
          py,
          count: math.max(left, 2),
          scale: scale,
          opacity: opacity,
        );
      }
      // One capsule left: its own pin, on its own spot.
      final only = _onlyOther(n, posedIds);
      if (only != null) add(only, only.x, only.y);
    }

    for (final (flight, frame) in transition.frames(_now)) {
      // The posed pin itself stays where it floats.
      if (posedIds.contains(flight.node.id)) continue;
      addHeld(
        flight.node,
        frame.x,
        frame.y,
        count: frame.count,
        scale: frame.scale,
        opacity: frame.opacity,
      );
    }
    for (final n in groups.at(level)) {
      if (!moving.contains(n.id) && near(n)) {
        addHeld(n, n.x, n.y);
      }
    }
    for (final n in _posed) {
      add(n, n.x, n.y);
    }
    // Gone ones, shrinking where they stood.
    for (final MapEntry(key: id, value: (n, at)) in _gone.entries) {
      if (now - at < shrinkMs && !ids.contains(id)) add(n, n.x, n.y, gone: at);
    }
    if (probe) {
      sentBySeq[seq] = Map.of(sent);
      sentBySeq.remove(seq - 60);
    }
    return {'type': 'FeatureCollection', 'features': features};
  }

  /// A piece, kept small (every frame of a split goes through Android's
  /// main thread): id, k (0 pin, 1 bubble), m (its picture), c (a bubble's
  /// number), s (its size, when not 1), o (a pin's place on the ring around
  /// a spot it shares, dp: [CapsuleGroups.fanOf]); 6 decimals (10 cm).
  static Map<String, dynamic> _feature(
    GroupNode n,
    double x,
    double y, {
    int? count,
    double scale = 1,
    int? appear,
    int? gone,
    (double, double)? fan,
  }) {
    final shown = count ?? n.count;
    double round(double v) => (v * 1e6).roundToDouble() / 1e6;
    return {
      'type': 'Feature',
      // The tap callback names a feature by this id.
      'id': n.id,
      'properties': {
        'id': n.id,
        'k': n.isBubble ? 1 : 0,
        'm': n.isBubble
            ? 'bubble_${MapLibreImages.bubbleLabel(shown)}'
            : 'pin_${n.color}',
        if (n.isBubble) 'c': shown,
        if (scale != 1) 's': (scale * 1000).roundToDouble() / 1000,
        'a': ?appear,
        'g': ?gone,
        // Drawn as the pins layer's icon offset, so the ring keeps its size
        // in dp at every zoom and grows and shrinks with the pin.
        if (fan case (final fx, final fy))
          'o': [(fx * 10).roundToDouble() / 10, (fy * 10).roundToDouble() / 10],
      },
      'geometry': {
        'type': 'Point',
        'coordinates': [
          round(GroupNode.longitudeOf(x)),
          round(GroupNode.latitudeOf(y)),
        ],
      },
    };
  }
}
