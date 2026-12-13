import 'package:flutter/material.dart';
import 'package:later/core/theme/app_colors.dart';
import 'package:later/core/theme/app_motion.dart';
import 'package:later/core/theme/app_text_styles.dart';
import '../drawn_icon.dart';

/// One toast, shown by [PopupNotificationService] at the top of the screen.
/// It slides down in 300 ms and goes up again in 200 ms when its time is up,
/// when it is tapped, or when it is swiped up (it follows the finger first).
class PopupNotification extends StatefulWidget {
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final Color iconColor;
  final String? icon;
  final bool enableExitAnimation;
  final VoidCallback onDismiss;

  /// A button on the toast's right ("Undo").
  final String? actionLabel;
  final VoidCallback? onAction;

  const PopupNotification({
    super.key,
    required this.message,
    required this.backgroundColor,
    required this.textColor,
    required this.iconColor,
    this.icon,
    required this.enableExitAnimation,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  /// Under the status bar.
  static const topGap = 8.0;

  /// A swipe shorter than this springs back.
  static const dismissDistance = 16.0;

  @override
  State<PopupNotification> createState() => PopupNotificationState();
}

class PopupNotificationState extends State<PopupNotification>
    with TickerProviderStateMixin {
  late final AnimationController _entry;
  late Animation<Offset> _slide;
  late Animation<double> _fade;
  AnimationController? _exit;
  bool _isExiting = false;

  /// How far the finger has pulled the toast up (never down).
  double _drag = 0;
  bool _dragging = false;

  /// Reduced motion: the toast is simply there, and simply goes.
  bool _reduced = false;

  @override
  void initState() {
    super.initState();
    _entry = AnimationController(duration: AppMotion.slow, vsync: this);
    _fade = CurvedAnimation(parent: _entry, curve: AppMotion.enter);
    _slide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entry, curve: AppMotion.enter));
    _entry.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = AppMotion.reduced(context);
    if (_reduced && !_isExiting) _entry.value = 1;
  }

  void startExitAnimation() {
    if (_isExiting || !mounted) return;
    _isExiting = true;
    if (_reduced || !widget.enableExitAnimation) {
      widget.onDismiss();
      return;
    }

    final exit = _exit = AnimationController(
      duration: AppMotion.standard,
      vsync: this,
    );
    final curve = CurvedAnimation(parent: exit, curve: AppMotion.exit);
    setState(() {
      _fade = Tween<double>(begin: 1, end: 0).animate(curve);
      _slide = Tween<Offset>(
        begin: Offset.zero,
        end: const Offset(0, -1),
      ).animate(curve);
    });
    exit.forward().then((_) {
      if (mounted) widget.onDismiss();
    });
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (_isExiting) return;
    setState(() {
      _dragging = true;
      _drag = (_drag + details.delta.dy).clamp(-240.0, 0.0);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    if (_isExiting) return;
    final flick = (details.primaryVelocity ?? 0) < -200;
    if (_drag < -PopupNotification.dismissDistance || flick) {
      startExitAnimation();
    } else {
      setState(() {
        _dragging = false;
        _drag = 0;
      });
    }
  }

  @override
  void dispose() {
    _entry.dispose();
    _exit?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final toast = Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: EdgeInsets.fromLTRB(
          16,
          widget.actionLabel == null ? 12 : 6,
          widget.actionLabel == null ? 16 : 8,
          widget.actionLabel == null ? 12 : 6,
        ),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: AppColors.mediaBlack.withAlpha((0.2 * 255).round()),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            if (widget.icon != null) ...[
              DrawnIcon(widget.icon!, color: widget.iconColor, size: 20),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                widget.message,
                style: TextStyle(
                  fontFamily: kAppFontFamily,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: widget.textColor,
                ),
              ),
            ),
            if (widget.actionLabel case final label?)
              Semantics(
                button: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: widget.onAction,
                  child: Container(
                    // A full-size target around the word.
                    constraints: const BoxConstraints(
                      minWidth: 64,
                      minHeight: 44,
                    ),
                    margin: const EdgeInsets.only(left: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontFamily: kAppFontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.brandGreen,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    return Positioned(
      top: MediaQuery.paddingOf(context).top + PopupNotification.topGap,
      left: 0,
      right: 0,
      child: Semantics(
        liveRegion: true,
        onDismiss: startExitAnimation,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          // With an action ("Undo") the whole toast does it: a tap beside
          // the word must not throw the undo away (owner, 11 Dec). A swipe
          // up still dismisses it.
          onTap: widget.onAction ?? startExitAnimation,
          onVerticalDragUpdate: _onDragUpdate,
          onVerticalDragEnd: _onDragEnd,
          onVerticalDragCancel: () => setState(() {
            _dragging = false;
            _drag = 0;
          }),
          child: AnimatedContainer(
            // Under the finger at once; springs back when it lets go.
            duration: _dragging
                ? Duration.zero
                : AppMotion.of(context, AppMotion.fast),
            curve: AppMotion.enter,
            transform: Matrix4.translationValues(0, _drag, 0),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(opacity: _fade, child: toast),
            ),
          ),
        ),
      ),
    );
  }
}
