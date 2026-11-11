import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../data/repositories/tilt_sensor/tilt_repository.dart';
import '../../../data/repositories/tilt_sensor/tilt_repository_impl.dart';
import '../../../domain/models/swipe_state.dart';
import '../../../domain/use_cases/events/process_pan_use_case.dart';
import '../../../domain/use_cases/events/process_tilt_use_case.dart';
import 'discover_events_view_model.dart';

class SwipeDeckViewModel extends ChangeNotifier {
  SwipeDeckViewModel({
    required DiscoverEventsViewModel discoverViewModel,
    TiltRepository? tiltRepository,
    ProcessTiltUseCase? processTiltUseCase,
    ProcessPanUseCase? processPanUseCase,
  })  : _discoverViewModel = discoverViewModel,
        _tiltRepository = tiltRepository ?? TiltRepositoryImpl(),
        _processTiltUseCase = processTiltUseCase ?? ProcessTiltUseCase(),
        _processPanUseCase = processPanUseCase ?? ProcessPanUseCase() {
    _initSensor();
  }

  final DiscoverEventsViewModel _discoverViewModel;
  final TiltRepository _tiltRepository;
  final ProcessTiltUseCase _processTiltUseCase;
  final ProcessPanUseCase _processPanUseCase;

  SwipeState _swipeState = const SwipeIdle();

  // Variables de calibración (Ahora almacenan radianes de alabeo puro)
  double? _referenceRoll;
  bool _needsTiltRecalibration = true;
  DateTime? _lastTiltTime;
  double _lastRoll = 0.0;

  double get dragOffset => _swipeState.dragOffset;
  double get swipeProgress => _swipeState.progress;
  double get rotation => _swipeState.rotation;
  bool get isAnimating => _swipeState.isAnimating;

  bool get isProcessingSwipe => _swipeState is SwipeAnimating && _swipeState.decision != SwipeDecision.none;
  bool get isSnappingBack => _swipeState is SwipeAnimating && _swipeState.decision == SwipeDecision.none;

  bool get _hasEvents => (_discoverViewModel.events).isNotEmpty;

  void _initSensor() {
    if (!_tiltRepository.isSupported) return;

    // Asumimos que el repositorio devuelve los 3 ejes del acelerómetro (x, y, z)
    _tiltRepository.startListening(
      onTiltUpdate: (double x, double y, double z) {
        if (!_hasEvents) return;

        final now = DateTime.now();

        // 1. Cálculo Universal del Alabeo (Roll) independientemente de si el móvil está de pie o acostado
        // Esto aisla el giro de "volante" relativo a la pantalla.
        final double currentRoll = math.atan2(x, math.sqrt(y * y + z * z));

        if (_needsTiltRecalibration || _referenceRoll == null || _lastTiltTime == null) {
          if (_swipeState is SwipeIdle) {
            _referenceRoll = currentRoll;
            _needsTiltRecalibration = false;
          }
          _lastRoll = currentRoll;
          _lastTiltTime = now;
          return;
        }

        final int dtMs = now.difference(_lastTiltTime!).inMilliseconds;
        double currentVelocity = 0.0;

        if (dtMs > 0) {
          currentVelocity = (currentRoll - _lastRoll).abs() / (dtMs / 1000.0);

          // Filtro anti-caos: El centro persigue suavemente al usuario si el movimiento es muy lento
          if (currentVelocity < 0.5 && _swipeState is SwipeIdle) {
            _referenceRoll = _referenceRoll! + (currentRoll - _referenceRoll!) * 0.08;
          }
        }

        _lastRoll = currentRoll;
        _lastTiltTime = now;

        // 2. Normalizamos la diferencia de radianes. 
        // math.pi / 4 (45 grados) equivaldrá al valor extremo (1.0).
        final double relativeTilt = (currentRoll - _referenceRoll!) / (math.pi / 4);

        _swipeState = _processTiltUseCase.execute(
          currentState: _swipeState,
          normalizedTilt: relativeTilt,
          tiltVelocity: currentVelocity,
        );
        
        notifyListeners();

        if (_swipeState.decision != SwipeDecision.none && _swipeState is! SwipeAnimating) {
          _executeSwipe(_swipeState.decision);
        }
      },
    );
  }

  void handlePanStart(DragStartDetails details) {
    if (isProcessingSwipe) return;
    
    // REGLA 3: Toque absoluto. Centramos la tarjeta instantáneamente y forzamos recalibración física.
    _swipeState = const SwipePanning(
      dragOffset: 0.0,
      progress: 0.0,
    );
    _needsTiltRecalibration = true; 
    notifyListeners();
  }

  void handlePanUpdate(DragUpdateDetails details, double screenWidth) {
    if (isProcessingSwipe) return;

    final double currentRatio = (_swipeState.dragOffset + details.delta.dx) / screenWidth;

    _swipeState = _processPanUseCase.updateDrag(
      currentState: _swipeState,
      deltaX: details.delta.dx,
      dragRatio: currentRatio,
    );
    notifyListeners();
  }

  void handlePanEnd(DragEndDetails details, double screenWidth) {
    if (isProcessingSwipe) return;

    final double currentRatio = _swipeState.dragOffset / screenWidth;

    _swipeState = _processPanUseCase.evaluateEnd(
      currentState: _swipeState,
      velocityX: details.velocity.pixelsPerSecond.dx,
      currentDragRatio: currentRatio,
    );

    if (_swipeState.decision != SwipeDecision.none) {
      _executeSwipe(_swipeState.decision, screenWidth * 1.2);
    } else {
      _triggerSnapBack();
    }
  }

  void _triggerSnapBack() {
    _swipeState = const SwipeAnimating(
      dragOffset: 0.0,
      rotation: 0.0,
      progress: 0.0,
      decision: SwipeDecision.none,
    );
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 200), () {
      _swipeState = const SwipeIdle();
      _needsTiltRecalibration = true; 
      notifyListeners();
    });
  }

  void _executeSwipe(SwipeDecision decision, [double exitDistance = 800.0]) {
    if (!_hasEvents) return;

    final topEvent = _discoverViewModel.events!.last;

    _swipeState = SwipeAnimating(
      dragOffset: decision == SwipeDecision.save ? exitDistance : -exitDistance,
      rotation: _swipeState.rotation,
      progress: decision == SwipeDecision.save ? 1.0 : -1.0,
      decision: decision,
    );
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (decision == SwipeDecision.save) {
        _discoverViewModel.saveEvent(topEvent);
      } else {
        _discoverViewModel.discardEvent(topEvent);
      }

      _swipeState = const SwipeIdle();
      _needsTiltRecalibration = true; 
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _tiltRepository.stopListening();
    super.dispose();
  }
}