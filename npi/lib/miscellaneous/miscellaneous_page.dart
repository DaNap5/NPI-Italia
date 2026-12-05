import 'dart:async';

import 'package:flutter/material.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import 'package:npi/miscellaneous/input/leap_hud_overlay.dart';
import 'package:npi/miscellaneous/input/leap_websocket_service.dart';
import 'data/service_catalog.dart';
import 'data/service_section_catalog.dart';
import 'input/leap_event.dart';
import 'input/leap_hud_overlay.dart';
import 'input/leap_websocket_service.dart';
import 'models/gesture_snapshot.dart';
import 'models/service_option.dart';
import 'utils/leap_gesture_label.dart';
import 'widgets/comedor_view.dart';
import 'widgets/miscellaneous_home_view.dart';
import 'widgets/service_details_dialog.dart';
import 'widgets/service_section_view.dart';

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
  StreamSubscription<LeapEvent>? _leapSubscription;
  Timer? _gestureLabelTimer;

  GestureSnapshot _gestureSnapshot = const GestureSnapshot(
    handDetected: false,
    gestureName: 'Sin detección',
  );
  String? _activeGestureLabel;
  int _currentPage = 0;
  int _sectionVisitVersion = 0;
  int? _highlightedServiceIndex;
  bool _isDialogOpen = false;

  List<ServiceOption> get _sectionServices => serviceCatalog
      .where(
        (service) =>
            service.id != 'cafeteria' &&
            findCategoriesForService(serviceSectionCatalog, service.id) != null,
      )
      .toList(growable: false);

  int get _lastPageIndex => _sectionServices.length + 1;

  @override
  void initState() {
    super.initState();
    _ownsLeapService = widget.leapService == null;
    _leapService = widget.leapService ?? LeapWebSocketService();
    _leapSubscription = _leapService.events.listen(_handleLeapEvent);
    if (_ownsLeapService) _leapService.connect();
  }

  @override
  void dispose() {
    _gestureLabelTimer?.cancel();
    _leapSubscription?.cancel();
    if (_ownsLeapService) _leapService.dispose();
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
        final handDetected = _gestureSnapshot.handDetected;
        _gestureSnapshot = GestureSnapshot(
          handDetected: handDetected,
          gestureName: handDetected ? 'Mano detectada' : 'Sin detección',
        );
      });
    });
  }

  int _computeGridIndex(double x, double y) {
    final column = x < 0.5 ? 0 : 1;
    final row = y < 0.55 ? 0 : 1;
    return (row * 2 + column).clamp(0, serviceCatalog.length - 1);
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted) return;

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        _gestureLabelTimer?.cancel();
        if (_gestureSnapshot.handDetected ||
            _highlightedServiceIndex != null ||
            _activeGestureLabel != null) {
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

      final hoveredIndex = _currentPage == 0
          ? _computeGridIndex(event.normalizedX, event.normalizedY)
          : null;
      final gestureName = _activeGestureLabel ?? 'Mano detectada';
      if (_highlightedServiceIndex != hoveredIndex ||
          !_gestureSnapshot.handDetected ||
          _gestureSnapshot.gestureName != gestureName) {
        setState(() {
          _highlightedServiceIndex = hoveredIndex;
          _gestureSnapshot = GestureSnapshot(
            handDetected: true,
            gestureName: gestureName,
          );
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    _setTemporaryGestureLabel(spanishLeapGestureLabel(event.gesture));

    if (_isDialogOpen) {
      if (event.gesture == LeapGestureType.closedFist) {
        Navigator.of(context).maybePop();
      }
      return;
    }

    if (_currentPage != 0) return;

    switch (event.gesture) {
      case LeapGestureType.swipeUp:
        _navigateToPage(_currentPage + 1);
        break;
      case LeapGestureType.swipeDown:
        _navigateToPage(_currentPage - 1);
        break;
      case LeapGestureType.pinch:
        final serviceIndex = _highlightedServiceIndex ?? 0;
        if (serviceIndex < serviceCatalog.length) {
      case LeapGestureType.closedFist:
        final serviceIndex = _highlightedServiceIndex;
        if (serviceIndex != null && serviceIndex < serviceCatalog.length) {
          _onServiceSelected(serviceCatalog[serviceIndex]);
        }
        break;
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeRight:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
      case LeapGestureType.openHand:
      case LeapGestureType.closedFist:
        break;
    }
  }

  Future<void> _onServiceSelected(ServiceOption service) async {
    final sectionIndex = _sectionServices.indexWhere(
      (section) => section.id == service.id,
    );
    final targetPage = service.id == 'cafeteria'
        ? 1
        : sectionIndex < 0
            ? null
            : sectionIndex + 2;

    if (targetPage != null) {
      setState(() => _gestureSnapshot = GestureSnapshot.mock);
      _navigateToPage(targetPage);
      return;
    }

    if (_isDialogOpen) return;
    _isDialogOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (context) => ServiceDetailsDialog(service: service),
      );
    } finally {
      _isDialogOpen = false;
    }
  }

  void _navigateToPage(int page) {
    if (!_pageController.hasClients ||
        page < 0 ||
        page > _lastPageIndex ||
        page == _currentPage) {
      return;
    }

    if (page > 0) {
      setState(() => _sectionVisitVersion++);
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _returnToHome() {
    setState(() => _gestureSnapshot = GestureSnapshot.mock);
    _navigateToPage(0);
  }

  void _returnHomeWithGesture() {
    setState(() => _gestureSnapshot = GestureSnapshot.returnGestureMock);
    _navigateToPage(0);
  }

  @override
  Widget build(BuildContext context) {
    return LeapHudOverlay(
      service: _leapService,
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          scrollDirection: Axis.vertical,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (page) => setState(() => _currentPage = page),
          children: [
            MiscellaneousHomeView(
              services: serviceCatalog,
              highlightedIndex: _highlightedServiceIndex,
              onServiceSelected: _onServiceSelected,
              onPrevious: _currentPage == 0
                  ? null
                  : () => _navigateToPage(_currentPage - 1),
              onNext: _currentPage == _lastPageIndex
                  ? null
                  : () => _navigateToPage(_currentPage + 1),
            ),
            ComedorView(
              key: ValueKey('cafeteria-$_sectionVisitVersion'),
              gestureSnapshot: _gestureSnapshot,
              leapEvents: _leapService.events,
              isActive: _currentPage == 1,
              onPrevious: _currentPage == 0
                  ? null
                  : () => _navigateToPage(_currentPage - 1),
              onNext: _currentPage == _lastPageIndex
                  ? null
                  : () => _navigateToPage(_currentPage + 1),
              onReturnToHome: _returnToHome,
              onMockReturnGesture: _returnHomeWithGesture,
            ),
            for (var index = 0; index < _sectionServices.length; index++)
              ServiceSectionView(
                key: ValueKey(
                  '${_sectionServices[index].id}-$_sectionVisitVersion',
                ),
                service: _sectionServices[index],
                categories:
                    findCategoriesForService(serviceSectionCatalog, _sectionServices[index].id)!,
                gestureSnapshot: _gestureSnapshot,
                leapEvents: _leapService.events,
                isActive: _currentPage == index + 2,
                onPrevious: _currentPage == 0
                    ? null
                    : () => _navigateToPage(_currentPage - 1),
                onNext: _currentPage == _lastPageIndex
                    ? null
                    : () => _navigateToPage(_currentPage + 1),
                onReturnToHome: _returnToHome,
                onMockReturnGesture: _returnHomeWithGesture,
              ),
          ],
        ),
      ),
    );
  }
}

