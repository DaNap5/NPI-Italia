import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import 'package:npi/miscellaneous/input/leap_hud_overlay.dart';
import 'package:npi/miscellaneous/input/leap_websocket_service.dart';
import 'package:npi/qr/qr_scanner_screen.dart';
import 'data/service_catalog.dart';
import 'models/gesture_snapshot.dart';
import 'models/service_option.dart';
import 'utils/leap_gesture_label.dart';
import 'utils/open_external_url.dart';
import 'widgets/comedor_view.dart';
import 'widgets/gesture_tutorial_overlay.dart';
import 'widgets/kiosk_screensaver_overlay.dart';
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
  // Timeout inattività per lo screensaver (modificabile facilmente per la demo)
  static const Duration _inactivityTimeout = Duration(seconds: 35);

  final PageController _pageController = PageController();
  final GlobalKey _homeGridKey = GlobalKey();
  final GlobalKey _tutorialButtonKey = GlobalKey();
  late final LeapWebSocketService _leapService;
  late final bool _ownsLeapService;
  StreamSubscription<LeapEvent>? _leapSubscription;
  Timer? _gestureLabelTimer;
  Timer? _inactivityTimer;

  GestureSnapshot _gestureSnapshot = const GestureSnapshot(
    handDetected: false,
    gestureName: 'Sin detección',
  );
  String? _activeGestureLabel;
  int _currentPage = 0;
  int _sectionVisitVersion = 0;
  int? _highlightedServiceIndex;
  bool _isTutorialButtonHighlighted = false;
  bool _isDialogOpen = false;

  bool get _isMobileDevice =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // Stato screensaver & tutorial contestuali
  bool _isScreensaverVisible = false;
  DateTime _ignoreGesturesUntil = DateTime.fromMillisecondsSinceEpoch(0);
  bool _skipAllTutorials = false;
  bool _hasSeenHomeTutorial = false;
  bool _hasSeenSectionTutorial = false;
  TutorialMode? _activeTutorial;

  bool get _isContentInteractive =>
      !_isScreensaverVisible && _activeTutorial == null;

  List<ServiceOption> get _sectionServices => serviceCatalog
      .where((service) => service.id != 'cafeteria')
      .toList(growable: false);

  Future<void> _openMobileQrScanner() async {
    _resetInactivityTimer();
    final scanned = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (!mounted || scanned == null || scanned.isEmpty) return;

    final uri = Uri.tryParse(scanned);
    if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
      await openExternalUrl(context, uri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('QR escaneado: $scanned')),
      );
    }
  }

  int get _lastPageIndex => _sectionServices.length + 1;

  @override
  void initState() {
    super.initState();
    _ownsLeapService = widget.leapService == null;
    _leapService = widget.leapService ?? LeapWebSocketService();
    _leapSubscription = _leapService.events.listen(_handleLeapEvent);
    if (_ownsLeapService) _leapService.connect();

    _activeTutorial = TutorialMode.home;
    _hasSeenHomeTutorial = true;
    _resetInactivityTimer();
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    _gestureLabelTimer?.cancel();
    _leapSubscription?.cancel();
    if (_ownsLeapService) _leapService.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = Timer(_inactivityTimeout, _enterScreensaver);
  }

  void _enterScreensaver() {
    if (!mounted || _isScreensaverVisible) return;

    final pageRoute = ModalRoute.of(context);
    final rootNav = Navigator.of(context, rootNavigator: true);
    final localNav = Navigator.of(context);

    bool isTargetRoute(Route<dynamic> route) =>
        (pageRoute != null && identical(route, pageRoute)) || route.isFirst;

    rootNav.popUntil(isTargetRoute);
    if (localNav != rootNav) {
      localNav.popUntil(isTargetRoute);
    }

    if (_pageController.hasClients && _currentPage != 0) {
      _pageController.jumpToPage(0);
    }
    setState(() {
      _currentPage = 0;
      _highlightedServiceIndex = null;
      _isTutorialButtonHighlighted = false;
      _isDialogOpen = false;
      _isScreensaverVisible = true;
      _skipAllTutorials = false;
      _hasSeenHomeTutorial = false;
      _hasSeenSectionTutorial = false;
      _activeTutorial = null;
    });
  }

  void _wakeFromScreensaver() {
    if (!mounted) return;
    _ignoreGesturesUntil =
        DateTime.now().add(const Duration(milliseconds: 700));
    _resetInactivityTimer();
    if (!_isScreensaverVisible) return;

    setState(() {
      _isScreensaverVisible = false;
      if (!_skipAllTutorials && !_hasSeenHomeTutorial) {
        _hasSeenHomeTutorial = true;
        _activeTutorial = TutorialMode.home;
      }
    });
  }

  void _dismissCurrentTutorial() {
    _ignoreGesturesUntil =
        DateTime.now().add(const Duration(milliseconds: 450));
    setState(() => _activeTutorial = null);
  }

  void _skipTutorialsForSession() {
    _ignoreGesturesUntil =
        DateTime.now().add(const Duration(milliseconds: 450));
    setState(() {
      _skipAllTutorials = true;
      _activeTutorial = null;
    });
  }

  void _openHomeTutorial() {
    _resetInactivityTimer();
    setState(() {
      _skipAllTutorials = false;
      _hasSeenSectionTutorial = false;
      _activeTutorial = TutorialMode.home;
    });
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

  Rect? _globalRectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted) return;

    if (event is LeapHandTracking) {
      if (event.isHandDetected) {
        if (_isScreensaverVisible) {
          _wakeFromScreensaver();
          return;
        }
        _resetInactivityTimer();
      } else {
        _gestureLabelTimer?.cancel();
        if (_gestureSnapshot.handDetected ||
            _highlightedServiceIndex != null ||
            _isTutorialButtonHighlighted ||
            _activeGestureLabel != null) {
          setState(() {
            _activeGestureLabel = null;
            _highlightedServiceIndex = null;
            _isTutorialButtonHighlighted = false;
            _gestureSnapshot = const GestureSnapshot(
              handDetected: false,
              gestureName: 'Sin detección',
            );
          });
        }
        return;
      }

      if (!_isContentInteractive) return;

      int? hoveredIndex;
      bool nextTutorialHighlighted = false;

      if (_currentPage == 0) {
        final size = MediaQuery.sizeOf(context);
        final pointer = Offset(
          event.normalizedX.clamp(0.0, 1.0) * size.width,
          event.normalizedY.clamp(0.0, 1.0) * size.height,
        );
        final tutRect = _globalRectOf(_tutorialButtonKey)?.inflate(12);
        final gridRect = _globalRectOf(_homeGridKey);

        if (tutRect != null && tutRect.contains(pointer)) {
          nextTutorialHighlighted = true;
        } else if (gridRect != null && gridRect.contains(pointer)) {
          final relX = ((pointer.dx - gridRect.left) / gridRect.width)
              .clamp(0.0, 0.9999);
          final relY = ((pointer.dy - gridRect.top) / gridRect.height)
              .clamp(0.0, 0.9999);
          final col = relX < 0.5 ? 0 : 1;
          final row = relY < 0.5 ? 0 : 1;
          hoveredIndex = (row * 2 + col).clamp(0, serviceCatalog.length - 1);
        }
      }

      final gestureName = _activeGestureLabel ?? 'Mano detectada';
      if (_highlightedServiceIndex != hoveredIndex ||
          _isTutorialButtonHighlighted != nextTutorialHighlighted ||
          !_gestureSnapshot.handDetected ||
          _gestureSnapshot.gestureName != gestureName) {
        setState(() {
          _highlightedServiceIndex = hoveredIndex;
          _isTutorialButtonHighlighted = nextTutorialHighlighted;
          _gestureSnapshot = GestureSnapshot(
            handDetected: true,
            gestureName: gestureName,
          );
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    _resetInactivityTimer();
    if (_isScreensaverVisible) {
      _wakeFromScreensaver();
      return;
    }

    if (DateTime.now().isBefore(_ignoreGesturesUntil)) return;
    if (_activeTutorial != null) return;

    _setTemporaryGestureLabel(spanishLeapGestureLabel(event.gesture));

    if (_isDialogOpen) {
      if (event.gesture == LeapGestureType.closedFist) {
        Navigator.of(context).maybePop();
      }
      return;
    }

    // Sulla Homepage sono attivi SOLO tracking (gestito sopra) e pinch.
    if (_currentPage != 0) return;

    switch (event.gesture) {
      case LeapGestureType.pinch:
        if (_isTutorialButtonHighlighted) {
          _openHomeTutorial();
          break;
        }
        final serviceIndex = _highlightedServiceIndex;
        if (serviceIndex != null && serviceIndex < serviceCatalog.length) {
          _onServiceSelected(serviceCatalog[serviceIndex]);
        }
        break;
      case LeapGestureType.swipeUp:
      case LeapGestureType.swipeDown:
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeRight:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
      case LeapGestureType.tiltLeft:
      case LeapGestureType.tiltRight:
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
      setState(() {
        _sectionVisitVersion++;
        if (!_skipAllTutorials && !_hasSeenSectionTutorial) {
          _hasSeenSectionTutorial = true;
          _activeTutorial = TutorialMode.section;
        }
      });
    }
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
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
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _resetInactivityTimer(),
        onPointerMove: (_) => _resetInactivityTimer(),
        child: Scaffold(
          floatingActionButton: _isMobileDevice && _isContentInteractive
              ? FloatingActionButton.extended(
                  onPressed: _openMobileQrScanner,
                  backgroundColor: const Color(0xFFFFCA28),
                  foregroundColor: const Color(0xFF08101E),
                  icon: const Icon(Icons.qr_code_scanner_rounded),
                  label: const Text(
                    'Escanear QR',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                )
              : null,
          body: Stack(
            children: [
              PageView(
                controller: _pageController,
                scrollDirection: Axis.vertical,
                physics: const NeverScrollableScrollPhysics(),
                onPageChanged: (page) => setState(() => _currentPage = page),
                children: [
                  MiscellaneousHomeView(
                    services: serviceCatalog,
                    highlightedIndex: _highlightedServiceIndex,
                    gridKey: _homeGridKey,
                    tutorialButtonKey: _tutorialButtonKey,
                    isTutorialHighlighted: _isTutorialButtonHighlighted,
                    onServiceSelected: _onServiceSelected,
                    onTutorialTap: _openHomeTutorial,
                    onOpenTutorial: _openHomeTutorial,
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
                    isActive: _currentPage == 1 && _isContentInteractive,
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
                      gestureSnapshot: _gestureSnapshot,
                      leapEvents: _leapService.events,
                      isActive:
                          _currentPage == index + 2 && _isContentInteractive,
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
              if (_activeTutorial != null && !_isScreensaverVisible)
                Positioned.fill(
                  child: GestureTutorialOverlay(
                    mode: _activeTutorial!,
                    leapEvents: _leapService.events,
                    onDismiss: _dismissCurrentTutorial,
                    onSkipAll: _skipTutorialsForSession,
                  ),
                ),
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: !_isScreensaverVisible,
                  child: AnimatedOpacity(
                    opacity: _isScreensaverVisible ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 350),
                    child: KioskScreensaverOverlay(
                      onWake: _wakeFromScreensaver,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}