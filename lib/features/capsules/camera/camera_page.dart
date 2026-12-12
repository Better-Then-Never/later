import 'dart:io';
import 'dart:async';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import '../../../app/entitlements_store.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/assets/app_assets.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/logging/perf_marks.dart';
import '../../../data/models/capsule.dart';
import '../../../data/services/app_image_cache.dart';
import '../../settings/device_settings_store.dart';
import 'package:later/shared/loading/later_loading.dart';
import 'package:later/core/theme/app_colors.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/core/theme/app_text_styles.dart';
import '../creation/creation_draft.dart';
import 'camera_controls.dart';
import '../../../app/session/session_controller.dart';

/// Why the camera cannot be shown. The message is chosen when the error view
/// is built, so it follows the app's language.
enum _CameraError { unavailable, accessDenied, startFailed }

/// A photo (or a loop's frames) the camera hands back to the Create page.
class CameraShot {
  const CameraShot(this.imagePath, {this.frames = const []});

  final String imagePath;
  final List<String> frames;
}

/// Full-screen camera used to take the photo of a new capsule.
///
/// Fixes BUG-050 (flash button did nothing), BUG-051 (camera not released
/// and re-initialised across app pause/resume), BUG-052 (black screen forever
/// without a camera or when init fails) and BUG-053 (double captures).
class CameraPage extends StatefulWidget {
  const CameraPage({
    super.key,
    this.initialPrivacy,
    this.recipientId,
    this.retake = false,
    this.guideUrl,
  });

  final CapsulePrivacy? initialPrivacy;

  /// The friend the capsule will be sent to, if any.
  final String? recipientId;

  /// Retake from the Create page: the new photo (or loop) goes back to it as
  /// a [CameraShot], so the title and words written there stay.
  final bool retake;

  /// "Take it again": an older photo of this place, faint over the picture
  /// so the new one lines up with it. Not part of the photo taken.
  final String? guideUrl;

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  CameraLensDirection _lens = CameraLensDirection.back;

  /// The old photo of [CameraPage.guideUrl] is shown over the picture.
  bool _guide = true;

  /// Off, then automatic (fires when it is dark), then always.
  FlashMode _flash = FlashMode.off;

  // Pinch to zoom and tap to focus (F-20/F-21).
  double _minZoom = 1;
  double _maxZoom = 1;

  /// Listened to by the zoom control alone: a pinch repaints that, not the
  /// whole page (camera rework).
  final _zoomNow = ValueNotifier<double>(1);
  final _pinching = ValueNotifier<bool>(false);
  double get _zoom => _zoomNow.value;
  double _zoomAtStart = 1;

  /// The zoom the camera was last asked for, and the one wanted now: only
  /// the newest is sent while the camera is still busy with the one before.
  double? _zoomWanted;
  bool _zoomSending = false;

  /// The timer: 0 (off), 3 or 10 seconds; and the seconds left while it
  /// runs.
  int _timerSeconds = 0;
  int? _countdown;
  Timer? _countdownTick;

  /// The unfinished capsule's card is open.
  bool _draftOpen = false;

  /// The last tap on the picture, for a double tap (flips the camera).
  DateTime? _lastTap;
  Offset? _lastTapAt;
  final _keys = FocusNode(debugLabel: 'camera keys');

  /// Exposure compensation (EV) after a tap to focus: the slider shows for
  /// a few seconds beside the picture.
  double _minExposure = 0;
  double _maxExposure = 0;
  double _exposure = 0;
  bool _showExposure = false;
  Timer? _exposureHint;
  Timer? _zoomHint;
  Offset? _focusAt;
  int _focusTick = 0;

  /// The white blink when the shutter fires (F-22: instant feedback).
  bool _shutterBlink = false;
  bool _capturing = false;

  /// The preview as it was at the tap, held still while CameraX takes the
  /// picture (about a second on the reference phone): the moment is
  /// visibly caught at once, and moving the phone afterwards changes
  /// nothing on screen (docs/feel/PERFORMANCE.md, camera).
  final _previewKey = GlobalKey();
  ui.Image? _frozen;

  /// Holding the shutter records a loop: frames one after another until
  /// it is released or [_maxFrames] are taken (the account's limit, B7).
  int get _maxFrames => EntitlementsStore.of(context).loopFrames;
  bool _looping = false;
  final List<String> _frames = [];

  /// Loop mode: a tap starts the loop and a second tap ends it (in photo
  /// mode a long press still records one).
  bool _loopMode = false;

  /// The capsule left unfinished last time, if any.
  CreationDraft? _draft;
  final _drafts = CreationDraftStore();

  Future<void> _loadDraft() async {
    final uid = context.read<SessionController>().uid;
    if (uid == null) return;
    final draft = await _drafts.load(uid);
    if (mounted && draft != null) setState(() => _draft = draft);
  }

  Future<void> _discardDraft() async {
    final uid = context.read<SessionController>().uid;
    setState(() {
      _draft = null;
      _draftOpen = false;
    });
    if (uid != null) await _drafts.discard(uid);
  }

  _CameraError? _error;

  /// The sensor's full size, as the phone's own camera takes it (camera
  /// rework): the picture is 3:4 and nothing of it is off screen.
  /// A loop is many frames one after another, shown small: those stay at
  /// 720p or 1080p as before, or each would take seconds to take and send.
  ResolutionPreset get _preset =>
      _loopMode ? _loopPreset : ResolutionPreset.max;
  ResolutionPreset _loopPreset = ResolutionPreset.high;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // The camera and the photo size chosen in Settings > Map and camera.
    final device = context.read<DeviceSettingsStore>();
    if (device.startCamera == StartCamera.front) {
      _lens = CameraLensDirection.front;
    }
    _loopPreset = device.photoQuality == PhotoQuality.high
        ? ResolutionPreset.veryHigh
        : ResolutionPreset.high;
    unawaited(_setup());
    if (!widget.retake) unawaited(_loadDraft());
  }

  @override
  void dispose() {
    _zoomHint?.cancel();
    _countdownTick?.cancel();
    _exposureHint?.cancel();
    _zoomNow.dispose();
    _pinching.dispose();
    _keys.dispose();
    _frozen?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    unawaited(_controller?.dispose());
    super.dispose();
  }

  /// The system permission dialog is open: it makes the app inactive, which
  /// must not tear the camera down (the first open used to fail).
  bool _askingPermission = false;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_askingPermission) return;
    final controller = _controller;
    if (state == AppLifecycleState.inactive) {
      // Release the camera for other apps while we are in the background.
      _controller = null;
      if (mounted) setState(() {});
      unawaited(controller?.dispose());
    } else if (state == AppLifecycleState.resumed && controller == null) {
      unawaited(_start());
    }
  }

  Future<void> _setup() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      AppLogger.warning('Could not list cameras', error: e);
    }
    if (_cameras.isEmpty) {
      if (mounted) setState(() => _error = _CameraError.unavailable);
      return;
    }
    // Asked here, before the camera starts (the onboarding may have been
    // skipped): the camera plugin's own request raced the page lifecycle.
    _askingPermission = true;
    final PermissionStatus status;
    try {
      status = await Permission.camera.request();
    } finally {
      _askingPermission = false;
    }
    if (!mounted) return;
    if (!status.isGranted) {
      setState(() => _error = _CameraError.accessDenied);
      return;
    }
    await _start();
  }

  CameraDescription _cameraFor(CameraLensDirection lens) => _cameras.firstWhere(
    (c) => c.lensDirection == lens,
    orElse: () => _cameras.first,
  );

  Future<void> _start() async {
    if (_cameras.isEmpty) return;
    final controller = CameraController(
      _cameraFor(_lens),
      _preset,
      enableAudio: false,
    );
    final old = _controller;
    _controller = controller;
    await old?.dispose();
    try {
      await controller.initialize();
      await controller.setFlashMode(_flash);
      final minZoom = await controller.getMinZoomLevel();
      final maxZoom = await controller.getMaxZoomLevel();
      if (minZoom < 1) await controller.setZoomLevel(1);
      var minExposure = 0.0, maxExposure = 0.0;
      try {
        minExposure = await controller.getMinExposureOffset();
        maxExposure = await controller.getMaxExposureOffset();
      } on CameraException catch (e) {
        AppLogger.debug('No exposure control: ${e.code}');
      }
      if (mounted) {
        setState(() {
          _error = null;
          _minZoom = minZoom;
          _maxZoom = maxZoom.clamp(minZoom, CameraZoom.most);
          // 1× is the main lens; below it is the wide one, where there is one.
          _zoomNow.value = minZoom > 1 ? minZoom : 1;
          _zoomWanted = null;
          _minExposure = minExposure;
          _maxExposure = maxExposure;
          _exposure = 0;
        });
      }
    } on CameraException catch (e) {
      AppLogger.warning('Camera init failed', error: e);
      if (!mounted) return;
      setState(
        () => _error = e.code == 'CameraAccessDenied'
            ? _CameraError.accessDenied
            : _CameraError.startFailed,
      );
    }
  }

  Future<void> _switchCamera() async {
    final hasFront = _cameras.any(
      (c) => c.lensDirection == CameraLensDirection.front,
    );
    final hasBack = _cameras.any(
      (c) => c.lensDirection == CameraLensDirection.back,
    );
    if (!hasFront || !hasBack || _capturing) return;
    _lens = _lens == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    await _start();
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    // Off, automatic, on, and the light that stays on (torch).
    final next = switch (_flash) {
      FlashMode.off => FlashMode.auto,
      FlashMode.auto => FlashMode.always,
      FlashMode.always => FlashMode.torch,
      FlashMode.torch => FlashMode.off,
    };
    try {
      await controller.setFlashMode(next);
      unawaited(HapticFeedback.selectionClick());
      if (mounted) setState(() => _flash = next);
    } on CameraException catch (e) {
      // e.g. front cameras without a flash; a camera without a torch skips
      // to off.
      AppLogger.debug('Flash mode $next not available: ${e.code}');
      if (next == FlashMode.torch) {
        try {
          await controller.setFlashMode(FlashMode.off);
          if (mounted) setState(() => _flash = FlashMode.off);
        } on CameraException catch (_) {}
      }
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (_capturing || controller == null || !controller.value.isInitialized) {
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    final frozen = _freeze();
    setState(() {
      _capturing = true;
      _shutterBlink = true;
      _frozen = frozen;
    });
    PerfMarks.nextFrame('camera.feedback');
    Future<void>.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _shutterBlink = false);
    });
    try {
      final picture = await controller.takePicture();
      PerfMarks.now('camera.file');
      if (!mounted) return;
      PerfMarks.nextFrame('creation.firstFrame');
      if (widget.retake) {
        Navigator.of(context).pop(CameraShot(picture.path));
        return;
      }
      await _replaceDraft();
      if (!mounted) return;
      await AppRoutes.toCapsuleCreation(
        context,
        imagePath: picture.path,
        privacy: widget.initialPrivacy,
        recipientId: widget.recipientId,
        replace: true,
      );
    } on CameraException catch (e) {
      AppLogger.warning('Taking the picture failed', error: e);
      if (mounted) {
        setState(() {
          _capturing = false;
          _frozen?.dispose();
          _frozen = null;
        });
      }
    }
  }

  /// A still of the preview as it is now, or null when it cannot be taken.
  ui.Image? _freeze() {
    if (AppMotion.reduced(context)) return null;
    final boundary = _previewKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary || !boundary.hasSize) return null;
    try {
      final still = boundary.toImageSync(
        pixelRatio: MediaQuery.devicePixelRatioOf(context),
      );
      AppLogger.debug('Camera freeze: ${still.width}x${still.height}');
      return still;
    } catch (e) {
      AppLogger.debug('Camera freeze unavailable: $e');
      return null;
    }
  }

  /// Records frames while the shutter is held (loop capsules).
  Future<void> _startLoop() async {
    final controller = _controller;
    if (_capturing || controller == null || !controller.value.isInitialized) {
      return;
    }
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _capturing = true;
      _looping = true;
      _frames.clear();
    });
    try {
      while (_looping && _frames.length < _maxFrames) {
        final picture = await controller.takePicture();
        if (!mounted) return;
        setState(() => _frames.add(picture.path));
        unawaited(HapticFeedback.selectionClick());
      }
    } on CameraException catch (e) {
      AppLogger.warning('Recording the loop failed', error: e);
    }
    if (!mounted) return;
    _looping = false;
    final frames = List.of(_frames);
    if (frames.isEmpty) {
      setState(() => _capturing = false);
      return;
    }
    // One frame is simply a photo.
    if (widget.retake) {
      Navigator.of(context).pop(
        CameraShot(frames.first, frames: frames.length > 1 ? frames : const []),
      );
      return;
    }
    await _replaceDraft();
    if (!mounted) return;
    await AppRoutes.toCapsuleCreation(
      context,
      imagePath: frames.first,
      framePaths: frames.length > 1 ? frames : const [],
      privacy: widget.initialPrivacy,
      recipientId: widget.recipientId,
      replace: true,
    );
  }

  /// Releasing the shutter: the frame being taken is the last one.
  void _stopLoop() {
    if (_looping) setState(() => _looping = false);
  }

  /// Shows [zoom] at once and asks the camera for it; while the camera is
  /// busy only the newest wish is kept, so a pinch never queues up.
  void _setZoom(double zoom) {
    final next = zoom.clamp(_minZoom, _maxZoom).toDouble();
    _zoomNow.value = next;
    _zoomWanted = next;
    if (!_zoomSending) unawaited(_sendZoom());
  }

  Future<void> _sendZoom() async {
    _zoomSending = true;
    try {
      while (_zoomWanted != null) {
        final controller = _controller;
        final zoom = _zoomWanted!;
        _zoomWanted = null;
        if (controller == null || !controller.value.isInitialized) break;
        try {
          await controller.setZoomLevel(zoom);
        } on CameraException catch (e) {
          AppLogger.debug('Zoom failed: ${e.code}');
        }
      }
    } finally {
      _zoomSending = false;
    }
  }

  /// Eases the zoom to [target] in a few steps (about 150 ms).
  Future<void> _zoomTo(double target) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    unawaited(HapticFeedback.selectionClick());
    final from = _zoom;
    final steps = AppMotion.reduced(context) ? 1 : 6;
    for (var i = 1; i <= steps; i++) {
      final t = AppMotion.standardCurve.transform(i / steps);
      if (!mounted) return;
      _setZoom(from + (target - from) * t);
      if (i < steps) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    }
  }

  Future<void> _setExposure(double value) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() => _exposure = value);
    _keepExposureVisible();
    try {
      await controller.setExposureOffset(value);
    } on CameraException catch (e) {
      AppLogger.debug('Exposure failed: ${e.code}');
    }
  }

  void _keepExposureVisible() {
    _exposureHint?.cancel();
    if (!_showExposure) setState(() => _showExposure = true);
    _exposureHint = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _showExposure = false);
    });
  }

  void _onScaleStart(ScaleStartDetails _) => _zoomAtStart = _zoom;

  void _onScaleUpdate(ScaleUpdateDetails details) {
    if (_controller == null || details.pointerCount < 2) return;
    final next = (_zoomAtStart * details.scale).clamp(_minZoom, _maxZoom);
    if ((next - _zoom).abs() < 0.005) return;
    _zoomHint?.cancel();
    _pinching.value = true;
    _setZoom(next.toDouble());
  }

  /// The ruler stays a moment after the fingers lift.
  void _onScaleEnd(ScaleEndDetails _) {
    if (!_pinching.value) return;
    _zoomHint?.cancel();
    _zoomHint = Timer(const Duration(milliseconds: 700), () {
      if (mounted) _pinching.value = false;
    });
  }

  /// A tap on the picture focuses there; a second one straight after, in
  /// the same place, flips to the other camera.
  void _onPictureTap(TapUpDetails details, Size size) {
    final now = DateTime.now();
    final last = _lastTap;
    final lastAt = _lastTapAt;
    if (last != null &&
        lastAt != null &&
        now.difference(last) < const Duration(milliseconds: 300) &&
        (details.localPosition - lastAt).distance < 48) {
      _lastTap = null;
      setState(() => _focusAt = null);
      unawaited(HapticFeedback.selectionClick());
      unawaited(_switchCamera());
      return;
    }
    _lastTap = now;
    _lastTapAt = details.localPosition;
    unawaited(_onTapToFocus(details, size));
  }

  /// The shutter, or a volume button. With the timer on, a photo is taken
  /// when it has counted down; pressing again while it counts stops it.
  void _shutter() {
    if (_draftOpen) return;
    if (_countdown != null) {
      _stopCountdown();
      return;
    }
    if (_loopMode) {
      _looping ? _stopLoop() : unawaited(_startLoop());
      return;
    }
    if (_timerSeconds == 0) {
      unawaited(_capture());
      return;
    }
    if (_capturing) return;
    unawaited(HapticFeedback.selectionClick());
    setState(() => _countdown = _timerSeconds);
    _countdownTick = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      final left = (_countdown ?? 1) - 1;
      if (left > 0) {
        unawaited(HapticFeedback.selectionClick());
        setState(() => _countdown = left);
        return;
      }
      timer.cancel();
      setState(() => _countdown = null);
      unawaited(_capture());
    });
  }

  void _stopCountdown() {
    _countdownTick?.cancel();
    if (mounted && _countdown != null) setState(() => _countdown = null);
  }

  /// Off, 3 seconds, 10 seconds.
  void _nextTimer() {
    unawaited(HapticFeedback.selectionClick());
    _stopCountdown();
    setState(
      () => _timerSeconds = switch (_timerSeconds) {
        0 => 3,
        3 => 10,
        _ => 0,
      },
    );
  }

  /// The volume buttons take the photo (Android hands them to the app).
  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.audioVolumeUp &&
        key != LogicalKeyboardKey.audioVolumeDown) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent && _controller != null && _error == null) {
      _shutter();
    }
    return KeyEventResult.handled;
  }

  /// A new photo takes the unfinished capsule's place: there is only ever
  /// one (owner, 12 Dec).
  Future<void> _replaceDraft() async {
    if (_draft == null) return;
    final uid = context.read<SessionController>().uid;
    _draft = null;
    if (uid != null) await _drafts.discard(uid);
  }

  Future<void> _onTapToFocus(TapUpDetails details, Size size) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    final point = Offset(
      (details.localPosition.dx / size.width).clamp(0.0, 1.0),
      (details.localPosition.dy / size.height).clamp(0.0, 1.0),
    );
    setState(() {
      _focusAt = details.localPosition;
      _focusTick++;
    });
    if (_maxExposure > _minExposure) _keepExposureVisible();
    unawaited(HapticFeedback.selectionClick());
    try {
      if (controller.value.focusPointSupported) {
        await controller.setFocusPoint(point);
      }
      if (controller.value.exposurePointSupported) {
        await controller.setExposurePoint(point);
      }
    } on CameraException catch (e) {
      AppLogger.debug('Focus failed: ${e.code}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mediaScrimStrong,
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final l10n = context.l10n;
    final error = _error;
    if (error != null) {
      return _ErrorView(
        message: switch (error) {
          _CameraError.unavailable => l10n.capsulesCameraUnavailable,
          _CameraError.accessDenied => l10n.capsulesCameraAccessDenied,
          _CameraError.startFailed => l10n.capsulesCameraStartFailed,
        },
      );
    }
    final controller = _controller;
    // Starting the camera: nothing for 300 ms, then the Later loader
    // (Figma "Loading states", rules 1 and 3).
    if (controller == null || !controller.value.isInitialized) {
      return const Center(child: LaterLoader());
    }

    final device = context.watch<DeviceSettingsStore>();
    final busy = _capturing || _countdown != null;
    final hint = !FeatureFlags.loopCapsules
        ? null
        : _loopMode
        ? l10n.capsulesCameraTapForLoop
        : l10n.capsulesCameraHoldForLoop;
    return PopScope(
      // Back closes the unfinished capsule's card first.
      canPop: !_draftOpen,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && _draftOpen) setState(() => _draftOpen = false);
      },
      child: Focus(
        focusNode: _keys,
        autofocus: true,
        onKeyEvent: _onKey,
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  _topBar(l10n, device),
                  // The whole picture, as it will be taken: nothing of it
                  // is off screen and nothing covers it but the zoom.
                  Expanded(
                    child: Center(child: _picture(controller, l10n, device)),
                  ),
                  _bottomBar(l10n, hint, busy),
                ],
              ),
              if (_draft case final draft?) _draftLayer(draft),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l10n, DeviceSettingsStore device) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 4, 8, 4),
    child: Row(
      children: [
        Semantics(
          button: true,
          label: l10n.commonBack,
          child: GestureDetector(
            onTap: () => Navigator.maybePop(context),
            child: Image.asset(AppIcons.cameraBack, width: 50, height: 50),
          ),
        ),
        const Spacer(),
        CameraTopButton(
          label: l10n.capsulesCameraGrid,
          on: device.cameraGrid,
          sign: CameraSign.grid,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            unawaited(device.setCameraGrid(!device.cameraGrid));
          },
        ),
        const SizedBox(width: 4),
        CameraTopButton(
          label: _timerSeconds == 0
              ? l10n.capsulesCameraTimerOff
              : l10n.capsulesCameraTimerOn(_timerSeconds),
          on: _timerSeconds > 0,
          sign: CameraSign.timer,
          text: _timerSeconds == 0
              ? null
              : l10n.capsulesCameraTimerSeconds(_timerSeconds),
          onTap: _nextTimer,
        ),
        const SizedBox(width: 4),
        Semantics(
          button: true,
          label: switch (_flash) {
            FlashMode.off => l10n.capsulesCameraFlashOff,
            FlashMode.auto => l10n.capsulesCameraFlashAuto,
            FlashMode.torch => l10n.capsulesCameraFlashTorch,
            _ => l10n.capsulesCameraFlashOn,
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggleFlash,
            // A 44 dp target around the 40 dp picture.
            child: Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      _flash == FlashMode.off
                          ? AppIcons.cameraFlashOff
                          : AppIcons.cameraFlashOn,
                      width: 40,
                      height: 40,
                    ),
                    // Automatic: the lit bolt with an "A"; the light that
                    // stays on: with its own letter.
                    if (_flash == FlashMode.auto || _flash == FlashMode.torch)
                      Positioned(
                        right: -4,
                        bottom: -2,
                        child: ExcludeSemantics(
                          child: Text(
                            _flash == FlashMode.auto
                                ? l10n.capsulesCameraFlashAutoBadge
                                : l10n.capsulesCameraFlashTorchBadge,
                            style: const TextStyle(
                              fontFamily: kAppFontFamily,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onMedia,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _picture(
    CameraController controller,
    AppLocalizations l10n,
    DeviceSettingsStore device,
  ) => Stack(
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: RepaintBoundary(
          key: _previewKey,
          child: CameraPreview(
            controller,
            child: LayoutBuilder(
              builder: (context, constraints) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onScaleEnd: _onScaleEnd,
                onTapUp: (d) => _onPictureTap(d, constraints.biggest),
                child: Stack(
                  children: [
                    // The frozen photo flies into the capsule card (the
                    // creation page's preview, B4).
                    if (_frozen case final frozen?)
                      Positioned.fill(
                        child: Hero(
                          tag: 'creation-photo',
                          flightShuttleBuilder: (context, animation, _, _, _) =>
                              AnimatedBuilder(
                                animation: animation,
                                builder: (context, _) => ClipRRect(
                                  borderRadius: BorderRadius.circular(25),
                                  child: RawImage(
                                    image: frozen,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                          child: RawImage(image: frozen, fit: BoxFit.fill),
                        ),
                      ),
                    if (_focusAt case final Offset at)
                      Positioned(
                        left: at.dx - 32,
                        top: at.dy - 32,
                        child: _FocusRing(key: ValueKey(_focusTick)),
                      ),
                    // Brightness, for a few seconds after a tap to focus
                    // (cameras without exposure control: none).
                    if (_maxExposure > _minExposure)
                      Positioned(
                        right: 8,
                        top: constraints.maxHeight / 2 - 90,
                        child: IgnorePointer(
                          ignoring: !_showExposure,
                          child: AnimatedOpacity(
                            opacity: _showExposure ? 1 : 0,
                            duration: AppMotion.of(context, AppMotion.fast),
                            child: _ExposureSlider(
                              value: _exposure,
                              min: _minExposure,
                              max: _maxExposure,
                              label: l10n.capsulesCameraExposure,
                              onChanged: _setExposure,
                            ),
                          ),
                        ),
                      ),
                    IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: _shutterBlink ? 0.85 : 0,
                        duration: AppMotion.quick,
                        child: const ColoredBox(
                          color: AppColors.onMedia,
                          child: SizedBox.expand(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      // Over the picture, outside what is frozen and kept.
      if (device.cameraGrid && _frozen == null)
        const Positioned.fill(child: CameraGridLines()),
      if (widget.guideUrl case final guide? when guide.isNotEmpty) ...[
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(25),
              child: AnimatedOpacity(
                opacity: _guide && _frozen == null ? 0.35 : 0,
                duration: AppMotion.of(context, AppMotion.fast),
                child: Image(
                  image: guide.startsWith('file:')
                      ? FileImage(File.fromUri(Uri.parse(guide)))
                      : AppImageCache.provider(guide),
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: 12,
          top: 12,
          child: Semantics(
            button: true,
            toggled: _guide,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _guide = !_guide),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: _guide ? AppColors.brandGreen : AppColors.mediaScrim,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    l10n.historyOldPhoto,
                    style: AppTextStyles.body.copyWith(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: AppColors.onMedia,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      // The timer counting down, large over the picture.
      if (_countdown case final left?)
        Positioned.fill(
          child: IgnorePointer(
            child: Center(
              child: Text(
                '$left',
                style: const TextStyle(
                  fontFamily: kAppFontFamily,
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onMedia,
                  shadows: [
                    Shadow(color: AppColors.mediaScrim, blurRadius: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      // The zoom on the picture's lower edge: numbers, or the ruler while
      // it is dragged or the picture pinched.
      if (_maxZoom > _minZoom && !_capturing)
        Positioned(
          left: 0,
          right: 0,
          bottom: 6,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(19),
            ),
            child: CameraZoomControl(
              zoom: _zoomNow,
              pinching: _pinching,
              min: _minZoom,
              max: _maxZoom,
              semanticLabel: l10n.capsulesCameraZoomTo,
              onZoom: _setZoom,
              onJump: (stop) => unawaited(_zoomTo(stop)),
            ),
          ),
        ),
    ],
  );

  Widget _bottomBar(AppLocalizations l10n, String? hint, bool busy) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Photo or loop, until something is being taken.
        if (FeatureFlags.loopCapsules)
          IgnorePointer(
            ignoring: busy,
            child: AnimatedOpacity(
              opacity: busy ? 0 : 1,
              duration: AppMotion.of(context, AppMotion.fast),
              child: _ModeSwitch(
                loop: _loopMode,
                onChanged: (loop) {
                  if (loop == _loopMode) return;
                  unawaited(HapticFeedback.selectionClick());
                  setState(() => _loopMode = loop);
                  // The other mode takes its pictures at another size.
                  unawaited(_start());
                },
              ),
            ),
          ),
        const SizedBox(height: 6),
        Row(
          children: [
            // The unfinished capsule, when there is one; else nothing.
            Expanded(
              child: Align(
                child: switch (_draft) {
                  final draft? when !busy => CameraDraftThumb(
                    draft: draft,
                    onTap: () {
                      unawaited(HapticFeedback.selectionClick());
                      setState(() => _draftOpen = true);
                    },
                  ),
                  _ => const SizedBox.square(dimension: 64),
                },
              ),
            ),
            Semantics(
              button: true,
              label: !FeatureFlags.loopCapsules
                  ? l10n.capsulesCameraTakePhoto
                  : !_loopMode
                  ? l10n.capsulesCameraTakePhotoOrLoop
                  : _looping
                  ? l10n.capsulesCameraStopLoop
                  : l10n.capsulesCameraStartLoop,
              child: GestureDetector(
                onTap: _shutter,
                onLongPressStart:
                    FeatureFlags.loopCapsules &&
                        !_loopMode &&
                        _countdown == null
                    ? (_) => unawaited(_startLoop())
                    : null,
                onLongPressEnd:
                    FeatureFlags.loopCapsules &&
                        !_loopMode &&
                        _countdown == null
                    ? (_) => _stopLoop()
                    : null,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Image.asset(
                      AppIcons.cameraShutter,
                      width: 100,
                      height: 100,
                    ),
                    // How much of the loop is recorded.
                    if (_looping || _frames.isNotEmpty)
                      SizedBox(
                        width: 108,
                        height: 108,
                        child: CircularProgressIndicator(
                          value: _frames.length / _maxFrames,
                          strokeWidth: 5,
                          color: AppColors.brandGreen,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Align(
                child: Semantics(
                  button: true,
                  label: l10n.capsulesCameraSwitch,
                  child: GestureDetector(
                    onTap: _switchCamera,
                    child: Image.asset(
                      AppIcons.cameraSwitch,
                      width: 50,
                      height: 50,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        // How to record a loop, or what the timer will do.
        SizedBox(
          height: 22,
          child: ExcludeSemantics(
            child: Text(
              busy
                  ? ''
                  : _timerSeconds > 0 && !_loopMode
                  ? l10n.capsulesCameraTimerHint(_timerSeconds)
                  : hint ?? '',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: kAppFontFamily,
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.onMediaMuted,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  /// The unfinished capsule's card over the dimmed camera: a tap outside
  /// closes it.
  Widget _draftLayer(CreationDraft draft) => Positioned.fill(
    child: IgnorePointer(
      ignoring: !_draftOpen,
      child: AnimatedOpacity(
        opacity: _draftOpen ? 1 : 0,
        duration: AppMotion.of(context, AppMotion.fast),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _draftOpen = false),
          child: ColoredBox(
            color: AppColors.mediaScrim,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 150),
                child: AnimatedScale(
                  scale: _draftOpen ? 1 : 0.96,
                  alignment: Alignment.bottomLeft,
                  duration: AppMotion.of(context, AppMotion.standard),
                  curve: AppMotion.emphasizedCurve,
                  // Taps on the card are its own.
                  child: GestureDetector(
                    onTap: () {},
                    child: CameraDraftCard(
                      draft: draft,
                      now: DateTime.now(),
                      onContinue: () => AppRoutes.toCapsuleCreation(
                        context,
                        imagePath: draft.imagePath,
                        framePaths: draft.framePaths,
                        recipientId: draft.recipientId,
                        draft: draft,
                        replace: true,
                      ),
                      onDelete: _discardDraft,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Image.asset(AppIcons.cameraBack, width: 50, height: 50),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.onMedia, fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The ring where the user tapped to focus: shrinks in, then fades out.
class _FocusRing extends StatefulWidget {
  const _FocusRing({super.key});

  @override
  State<_FocusRing> createState() => _FocusRingState();
}

class _FocusRingState extends State<_FocusRing>
    with SingleTickerProviderStateMixin {
  // Shrinks in, holds, fades: 350 ms in all (the style rule's longest).
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: AppMotion.reveal,
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = AppMotion.reduced(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          if (t >= 1) return const SizedBox.shrink();
          // Reduced motion: the ring just shows where it focused, then goes.
          final scale = still
              ? 1.0
              : 1.25 - 0.25 * Curves.easeOut.transform((t / 0.4).clamp(0, 1));
          final fade = still || t < 0.7 ? 1.0 : 1 - (t - 0.7) / 0.3;
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                // Faded through the colour: no opacity layer.
                border: Border.all(
                  color: AppColors.onMedia.withValues(alpha: fade),
                  width: 2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A slim vertical brightness slider: drag up for brighter.
class _ExposureSlider extends StatelessWidget {
  const _ExposureSlider({
    required this.value,
    required this.min,
    required this.max,
    required this.label,
    required this.onChanged,
  });

  final double value;
  final double min;
  final double max;
  final String label;
  final ValueChanged<double> onChanged;

  static const _height = 180.0;

  @override
  Widget build(BuildContext context) {
    final t = ((value - min) / (max - min)).clamp(0.0, 1.0);
    void at(double dy) =>
        onChanged(max - (dy / _height).clamp(0.0, 1.0) * (max - min));
    return Semantics(
      slider: true,
      label: label,
      value: value.toStringAsFixed(1),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragUpdate: (d) => at(d.localPosition.dy),
        onTapDown: (d) => at(d.localPosition.dy),
        child: SizedBox(
          width: 44,
          height: _height,
          child: CustomPaint(painter: _ExposurePainter(1 - t)),
        ),
      ),
    );
  }
}

class _ExposurePainter extends CustomPainter {
  const _ExposurePainter(this.position);

  /// 0 at the top (brightest), 1 at the bottom.
  final double position;

  @override
  void paint(Canvas canvas, Size size) {
    final x = size.width / 2;
    final track = Paint()
      ..color = AppColors.onMediaMuted
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(x, 8), Offset(x, size.height - 8), track);
    final y = 8 + (size.height - 16) * position;
    canvas
      ..drawCircle(Offset(x, y), 10, Paint()..color = AppColors.placeYellow)
      ..drawCircle(
        Offset(x, y),
        10,
        Paint()
          ..color = AppColors.onMedia
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_ExposurePainter old) => old.position != position;
}

/// "Photo | Loop" above the shutter: a dark pill, the chosen side white.
class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.loop, required this.onChanged});

  final bool loop;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget side(String text, bool selected, bool value) => Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(value),
        child: AnimatedContainer(
          duration: AppMotion.of(context, AppMotion.fast),
          curve: AppMotion.standardCurve,
          constraints: const BoxConstraints(minHeight: 44, minWidth: 76),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? AppColors.onMedia : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: kAppFontFamily,
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: selected ? AppColors.mediaBlack : AppColors.onMedia,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.mediaScrim,
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          side(l10n.capsulesCameraModePhoto, !loop, false),
          side(l10n.capsulesCameraModeLoop, loop, true),
        ],
      ),
    );
  }
}
