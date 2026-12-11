import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'leap_event.dart';
import 'leap_websocket_service.dart';
import '../utils/leap_gesture_label.dart';

class LeapHudOverlay extends StatefulWidget {
  final Widget child;
  final LeapWebSocketService service;

  const LeapHudOverlay({
    super.key,
    required this.child,
    required this.service,
  });

  static LeapWebSocketService? serviceOf(BuildContext context) {
    return context.findAncestorWidgetOfExactType<LeapHudOverlay>()?.service;
  }

  @override
  State<LeapHudOverlay> createState() => _LeapHudOverlayState();
}

class _LeapHudOverlayState extends State<LeapHudOverlay> {
  StreamSubscription<LeapEvent>? _sub;
  OverlayEntry? _cursorEntry;
  bool _handDetected = false;
  double _normX = 0.5;
  double _normY = 0.5;
  double _progress = 0.0;
  bool _overInteractive = false;
  bool _hitTestPending = false;
  String? _lastGestureLabel;
  Timer? _badgeTimer;

  @override
  void initState() {
    super.initState();
    _sub = widget.service.events.listen(_handleEvent);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mountOverlayEntry();
    });
  }

  void _mountOverlayEntry() {
    if (!mounted || _cursorEntry != null) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _mountOverlayEntry());
      return;
    }
    _cursorEntry = OverlayEntry(builder: _buildOverlayContent);
    overlay.insert(_cursorEntry!);
    _scheduleInteractiveHitTest();
  }

  Offset _globalPointerOffset(Size screenSize) {
    return Offset(
      (_normX.clamp(0.0, 1.0)) * screenSize.width,
      (_normY.clamp(0.0, 1.0)) * screenSize.height,
    );
  }

  void _scheduleInteractiveHitTest() {
    if (!mounted || _hitTestPending) return;
    _hitTestPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _hitTestPending = false;
      if (!mounted) return;
      final nextOverInteractive = _computeOverInteractiveSafe();
      if (nextOverInteractive != _overInteractive) {
        _overInteractive = nextOverInteractive;
        _cursorEntry?.markNeedsBuild();
      }
    });
  }

  bool _computeOverInteractiveSafe() {
    if (!_handDetected || !mounted) return false;
    try {
      final view = View.maybeOf(context);
      if (view == null) return false;
      final size = view.physicalSize / view.devicePixelRatio;
      if (size.isEmpty) return false;
      final globalPos = _globalPointerOffset(size);
      final result = HitTestResult();
      WidgetsBinding.instance.hitTestInView(result, globalPos, view.viewId);
      return result.path.any((entry) {
        final target = entry.target;
        return target is RenderPointerListener ||
            target is RenderSemanticsGestureHandler ||
            target is RenderMouseRegion;
      });
    } on AssertionError {
      return false;
    } catch (_) {
      return false;
    }
  }

  void _dispatchRealTapAt(Offset globalPos) {
    final view = View.maybeOf(context);
    if (view == null) return;
    final viewId = view.viewId;
    const pointerId = 999;

    try {
      GestureBinding.instance.handlePointerEvent(
        PointerDownEvent(
          pointer: pointerId,
          position: globalPos,
          kind: PointerDeviceKind.mouse,
          buttons: kPrimaryMouseButton,
          viewId: viewId,
        ),
      );
      GestureBinding.instance.handlePointerEvent(
        PointerUpEvent(
          pointer: pointerId,
          position: globalPos,
          kind: PointerDeviceKind.mouse,
          viewId: viewId,
        ),
      );
    } on AssertionError {
      // Evita crash se un target sta completando il layout nello stesso frame.
    }
  }

  void _handleEvent(LeapEvent event) {
    if (!mounted) return;

    if (event is LeapHandTracking) {
      _handDetected = event.isHandDetected;
      _normX = event.normalizedX;
      _normY = event.normalizedY;
      _progress = event.gestureProgress;
      if (!_handDetected) {
        _overInteractive = false;
      }
      _cursorEntry?.markNeedsBuild();
      _scheduleInteractiveHitTest();
    } else if (event is LeapGestureDetected) {
      final isModalActive = ModalRoute.of(context)?.isCurrent == false;
      if (event.gesture == LeapGestureType.pinch && _handDetected && isModalActive) {
        final view = View.maybeOf(context);
        if (view != null) {
          final size = view.physicalSize / view.devicePixelRatio;
          _dispatchRealTapAt(_globalPointerOffset(size));
        }
      }

      _badgeTimer?.cancel();
      _lastGestureLabel = spanishLeapGestureLabel(event.gesture);
      _cursorEntry?.markNeedsBuild();

      _badgeTimer = Timer(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        _lastGestureLabel = null;
        _cursorEntry?.markNeedsBuild();
      });
    }
  }

  @override
  void dispose() {
    _badgeTimer?.cancel();
    _sub?.cancel();
    _cursorEntry?.remove();
    _cursorEntry?.dispose();
    super.dispose();
  }

  Widget _buildOverlayContent(BuildContext overlayContext) {
    final size = MediaQuery.sizeOf(overlayContext);
    final pointer = _globalPointerOffset(size);
    final overInteractive = _handDetected && _overInteractive;

    return IgnorePointer(
      child: SizedBox(
        width: size.width,
        height: size.height,
        child: Stack(
          children: [
            if (_handDetected)
              Positioned(
                left: (pointer.dx - 18).clamp(
                  0.0,
                  (size.width - 36).clamp(0.0, double.infinity),
                ),
                top: (pointer.dy - 18).clamp(
                  0.0,
                  (size.height - 36).clamp(0.0, double.infinity),
                ),
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    value: _progress > 0 ? _progress : 1.0,
                    strokeWidth: overInteractive ? 3.8 : 3.0,
                    color: _progress > 0
                        ? Colors.amber
                        : overInteractive
                            ? const Color(0xFF00E676)
                            : const Color(0xBF64FFDA),
                  ),
                ),
              ),
            if (_lastGestureLabel != null)
              Positioned(
                top: 48,
                right: 16,
                child: Material(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.pan_tool_alt,
                          color: Colors.tealAccent,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _lastGestureLabel!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}