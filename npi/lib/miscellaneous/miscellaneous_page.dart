import 'dart:async';

import 'package:flutter/material.dart';

import '../input/leap_event.dart';
import '../input/leap_hud_overlay.dart';
import '../input/leap_websocket_service.dart';
import 'data/service_catalog.dart';
import 'models/gesture_snapshot.dart';
import 'models/service_option.dart';
import 'widgets/comedor_view.dart';
import 'widgets/miscellaneous_home_view.dart';
import 'widgets/service_details_dialog.dart';

class MiscellaneousPage extends StatefulWidget {
  final LeapWebSocketService? leapService;

  const MiscellaneousPage({super.key, this.leapService});

  @override
  State<MiscellaneousPage> createState() => _MiscellaneousPageState();
}

class _MiscellaneousPageState extends State<MiscellaneousPage> {
  final PageController _pageController = PageController();
  late final LeapWebSocketService _leapService;
  late final bool _ownsLeapService;
  StreamSubscription<LeapEvent>? _leapSub;
  Timer? _gestureLabelTimer;

  GestureSnapshot _gestureSnapshot = const GestureSnapshot(
    handDetected: false,
    gestureName: 'Sin detección',
  );
  String? _activeGestureLabel;
  int _currentPage = 0;
  int? _highlightedServiceIndex;
  bool _isDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _ownsLeapService = widget.leapService == null;
    _leapService = widget.leapService ?? (LeapWebSocketService()..connect());
    _leapSub = _leapService.events.listen(_handleLeapEvent);
  }

  @override
  void dispose() {
    _gestureLabelTimer?.cancel();
    _leapSub?.cancel();
    if (_ownsLeapService) {
      _leapService.dispose();
    }
    _pageController.dispose();
    super.dispose();
  }

  void _setTemporaryGestureLabel(String label) {
    _gestureLabelTimer?.cancel();
    setState(() {
      _activeGestureLabel = label;
      _gestureSnapshot = GestureSnapshot(
        handDetected: true,
        gestureName: label,
      );
    });
    _gestureLabelTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _activeGestureLabel = null;
        if (_gestureSnapshot.handDetected) {
          _gestureSnapshot = const GestureSnapshot(
            handDetected: true,
            gestureName: 'Mano detectada',
          );
        }
      });
    });
  }

  int _computeGridIndex(double x, double y) {
    final col = x < 0.5 ? 0 : 1;
    final row = y < 0.55 ? 0 : 1;
    final idx = row * 2 + col;
    return idx.clamp(0, serviceCatalog.length - 1);
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted) return;

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        if (_gestureSnapshot.handDetected || _highlightedServiceIndex != null) {
          setState(() {
            _activeGestureLabel = null;
            _highlightedServiceIndex = null;
            _gestureSnapshot = const GestureSnapshot(
              handDetected: false,
              gestureName: 'Sin detección',
            );
          });
        }
        return;
      }

      final hoveredIndex =
          _currentPage == 0 ? _computeGridIndex(event.normalizedX, event.normalizedY) : null;

      setState(() {
        _highlightedServiceIndex = hoveredIndex;
        _gestureSnapshot = GestureSnapshot(
          handDetected: true,
          gestureName: _activeGestureLabel ?? 'Mano detectada',
        );
      });
      return;
    }

    if (event is LeapGestureDetected) {
      final label = _spanishGestureName(event.gesture);
      _setTemporaryGestureLabel(label);

      // Si hay un diálogo de detalle abierto, cerrarlo con mano abierta, puño o regreso
      if (_isDialogOpen) {
        if (event.gesture == LeapGestureType.openHand ||
            event.gesture == LeapGestureType.closedFist ||
            event.gesture == LeapGestureType.swipeRight ||
            event.gesture == LeapGestureType.pinch) {
          Navigator.of(context).maybePop();
        }
        return;
      }

      // Gestos en la página 0 (Servicios)
      if (_currentPage == 0) {
        switch (event.gesture) {
          case LeapGestureType.swipeLeft:
            _navigateToPage(1);
            break;
          case LeapGestureType.pinch:
          case LeapGestureType.closedFist:
            final idx = _highlightedServiceIndex ?? 0;
            if (idx >= 0 && idx < serviceCatalog.length) {
              _onServiceSelected(serviceCatalog[idx]);
            }
            break;
          default:
            break;
        }
      }
    }
  }

  String _spanishGestureName(LeapGestureType gesture) {
    switch (gesture) {
      case LeapGestureType.swipeLeft:
        return 'Deslizar izquierda';
      case LeapGestureType.swipeRight:
        return 'Gesto de regreso';
      case LeapGestureType.swipeUp:
        return 'Deslizar arriba';
      case LeapGestureType.swipeDown:
        return 'Deslizar abajo';
      case LeapGestureType.openHand:
        return 'Mano abierta';
      case LeapGestureType.closedFist:
        return 'Puño cerrado';
      case LeapGestureType.pinch:
        return 'Seleccionar';
    }
  }

  void _navigateToPage(int page) {
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _onServiceSelected(ServiceOption service) async {
    if (service.id == 'cafeteria') {
      _navigateToPage(1);
      return;
    }

    if (_isDialogOpen) return;
    _isDialogOpen = true;
    await showDialog<void>(
      context: context,
      builder: (context) => ServiceDetailsDialog(service: service),
    );
    _isDialogOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    return LeapHudOverlay(
      service: _leapService,
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (page) => setState(() => _currentPage = page),
          children: [
            MiscellaneousHomeView(
              services: serviceCatalog,
              gestureSnapshot: _gestureSnapshot,
              highlightedIndex: _highlightedServiceIndex,
              onServiceSelected: _onServiceSelected,
              onPrevious: _currentPage == 0 ? null : () => _navigateToPage(0),
              onNext: _currentPage == 1 ? null : () => _navigateToPage(1),
            ),
            ComedorView(
              gestureSnapshot: _gestureSnapshot,
              leapEvents: _leapService.events,
              isActive: _currentPage == 1,
              onGestureLabel: _setTemporaryGestureLabel,
              onPrevious: _currentPage == 0 ? null : () => _navigateToPage(0),
              onNext: _currentPage == 1 ? null : () => _navigateToPage(1),
            ),
          ],
        ),
      ),
    );
  }
}
