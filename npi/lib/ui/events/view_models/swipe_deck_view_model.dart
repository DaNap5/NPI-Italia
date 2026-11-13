import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../../data/repositories/tilt_sensor/tilt_repository.dart';
import '../../../data/repositories/tilt_sensor/tilt_repository_impl.dart';
import '../../../domain/models/swipe_state.dart';
import '../../../domain/use_cases/events/process_pan_use_case.dart';
import '../../../domain/use_cases/events/process_tilt_use_case.dart';
import 'discover_events_view_model.dart';
// TUTORIAL: Importa el manager
import '../../../domain/use_cases/events/tilt_tutorial_manager.dart'; 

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

  // TUTORIAL: Instancia del manager
  final TiltTutorialManager tutorialManager = TiltTutorialManager();

  SwipeState _swipeState = const SwipeIdle();
  final Stopwatch _stopwatch = Stopwatch();
  int _lastElapsedMicros = 0;

  double _currentTiltAngle = 0.0;
  double _tiltCooldownRemaining = 0.0;
  
  SwipeDecision _lockedDirection = SwipeDecision.none;
  
  static const double _maxTiltRadianThreshold = math.pi / 6.0; 

  double get dragOffset => _swipeState.dragOffset;
  double get swipeProgress => _swipeState.progress;
  double get rotation => _swipeState.rotation;
  bool get isAnimating => _swipeState.isAnimating;
  
  bool get isProcessingSwipe =>
      _swipeState is SwipeAnimating && _swipeState.decision != SwipeDecision.none;
      
  bool get isSnappingBack =>
      _swipeState is SwipeAnimating && _swipeState.decision == SwipeDecision.none;
      
  bool get _hasEvents => (_discoverViewModel.events ?? []).isNotEmpty;

  // TUTORIAL: Método para iniciar el tutorial al darle al botón reset
  void resetTutorial() {
    if (!_tiltRepository.isSupported) return;
    _currentTiltAngle = 0.0;
    _lockedDirection = SwipeDecision.none;
    _triggerSnapBack();
    tutorialManager.start();
  }

  void _initSensor() {
    if (!_tiltRepository.isSupported) return;

    _stopwatch.start();
    _lastElapsedMicros = _stopwatch.elapsedMicroseconds;

    _tiltRepository.startListening(
      samplingPeriod: const Duration(milliseconds: 16),
      onSensorUpdate: (ax, ay, az, gx, gy, gz) {
        if (!_hasEvents) return;
        
        final int nowMicros = _stopwatch.elapsedMicroseconds;
        final double dt = (nowMicros - _lastElapsedMicros) / 1000000.0;
        _lastElapsedMicros = nowMicros;

        if (dt <= 0 || dt > 0.5) return;

        // TUTORIAL: Si estamos aprendiendo a usar el dedo, ignoramos el giroscopio
        if (tutorialManager.isPanPhase) {
          _currentTiltAngle = 0.0;
          return;
        }

        final double totalAccel = math.sqrt(ax * ax + ay * ay + az * az);
        final double accelDeviation = (totalAccel - 9.8).abs();
        final double absGyro = gz.abs();
        
        final bool isAnimatingOrPanning = _swipeState is SwipeAnimating || _swipeState is SwipePanning;

        final bool isCancel = accelDeviation >= 3.0 || absGyro >= 7.0;

        if (isCancel) {
          if (!isAnimatingOrPanning) {
            _tiltCooldownRemaining = 0.45; 
            _currentTiltAngle = 0.0;       
            _lockedDirection = SwipeDecision.none;
            _triggerSnapBack();            
            return;                        
          }
        } else {
          final bool isSuspension = accelDeviation > 1.5 || absGyro > 4.5;
          if (isSuspension && !isAnimatingOrPanning) {
            double gyroFactor = 0.0;
            if (absGyro > 4.5) {
              gyroFactor = (absGyro - 4.5) / (7.0 - 4.5);
            }
            
            double accelFactor = 0.0;
            if (accelDeviation > 1.5) {
              accelFactor = (accelDeviation - 1.5) / (3.0 - 1.5);
            }
            
            final double maxFactor = math.max(gyroFactor, accelFactor).clamp(0.0, 1.0);
            final double calculatedCooldown = maxFactor * 0.15; 
            
            if (calculatedCooldown > _tiltCooldownRemaining) {
              _tiltCooldownRemaining = calculatedCooldown;
            }
          }
        }

        if (_tiltCooldownRemaining > 0) {
          _tiltCooldownRemaining -= dt;
        } else {
          double linearPenalty = 1.0;
          if (accelDeviation > 1.2) {
            linearPenalty = 1.0 - ((accelDeviation - 1.2) / 1.8).clamp(0.0, 1.0) * 0.8;
          }
          final double lateralGyroRate = gz * linearPenalty; 
          
          if (lateralGyroRate.abs() > 0.3) {
            _currentTiltAngle += lateralGyroRate * dt;
            _currentTiltAngle *= 0.99; 
          } else {
            _currentTiltAngle *= 0.95; 
            if (_currentTiltAngle.abs() < 0.01) {
               _currentTiltAngle = 0.0;
            }
          }
        }

        _currentTiltAngle = _currentTiltAngle.clamp(
          -_maxTiltRadianThreshold * 1.2, 
          _maxTiltRadianThreshold * 1.2,
        );

        double normalizedTilt = (_currentTiltAngle / _maxTiltRadianThreshold).clamp(-1.0, 1.0);

        if (_lockedDirection == SwipeDecision.save) {
          if (normalizedTilt < 0.35) {
            _lockedDirection = SwipeDecision.none;
          } else if (normalizedTilt > 0) {
            normalizedTilt = 0.0;
          }
        } else if (_lockedDirection == SwipeDecision.discard) {
          if (normalizedTilt > -0.35) {
            _lockedDirection = SwipeDecision.none;
          } else if (normalizedTilt < 0) {
            normalizedTilt = 0.0;
          }
        }

        if (isAnimatingOrPanning) return;

        final SwipeState nextState = _processTiltUseCase.execute(
          currentState: _swipeState,
          normalizedTilt: normalizedTilt,
          dt: dt,
        );

        if (nextState.hasVisualChangeFrom(_swipeState)) {
          _swipeState = nextState;
          notifyListeners();

          if (_swipeState.decision != SwipeDecision.none && _swipeState is! SwipeAnimating) {
            // TUTORIAL: Le avisamos de que este gesto viene del Tilt
            _executeSwipe(_swipeState.decision, isFromPan: false);
          }
        } else {
          _swipeState = nextState; 
        }
      },
    );
  }

  void handlePanStart(DragStartDetails details) {
    // TUTORIAL: Bloquear el dedo si estamos aprendiendo a inclinar
    if (isProcessingSwipe || tutorialManager.isTiltPhase) return;

    _swipeState = const SwipePanning(dragOffset: 0.0, progress: 0.0);
    _tiltCooldownRemaining = 0.0;
    notifyListeners();
  }

  void handlePanUpdate(DragUpdateDetails details, double screenWidth) {
    if (isProcessingSwipe || tutorialManager.isTiltPhase) return;

    final double currentRatio = (_swipeState.dragOffset + details.delta.dx) / screenWidth;
    _swipeState = _processPanUseCase.updateDrag(
      currentState: _swipeState,
      deltaX: details.delta.dx,
      dragRatio: currentRatio,
    );
    notifyListeners();
  }

  void handlePanEnd(DragEndDetails details, double screenWidth) {
    if (isProcessingSwipe || tutorialManager.isTiltPhase) return;

    final double currentRatio = _swipeState.dragOffset / screenWidth;
    _swipeState = _processPanUseCase.evaluateEnd(
      currentState: _swipeState,
      velocityX: details.velocity.pixelsPerSecond.dx,
      currentDragRatio: currentRatio,
    );

    if (_swipeState.decision != SwipeDecision.none) {
      // TUTORIAL: Le avisamos de que este gesto viene de deslizar el dedo
      _executeSwipe(_swipeState.decision, exitDistance: screenWidth * 1.2, isFromPan: true);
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
      notifyListeners();
    });
  }

  // TUTORIAL: Cambiamos a parámetros nombrados para incluir 'isFromPan'
  void _executeSwipe(SwipeDecision decision, {double exitDistance = 800.0, bool isFromPan = false}) {
    if (!_hasEvents) return;

    // TUTORIAL INTERCEPTION: Si el tutorial está activo, NUNCA dejamos que la tarjeta salga
    if (tutorialManager.isActive) {
      final bool correctGesture = tutorialManager.handleGesture(decision, isFromPan: isFromPan);
      
      if (correctGesture) {
        _lockedDirection = decision;
        if (isFromPan) _currentTiltAngle = 0.0;
      }
      
      // Haya acertado o fallado el paso, la tarjeta siempre vuelve al centro en el tutorial
      _triggerSnapBack();
      return; 
    }

    // A partir de aquí, tu código original INTACTO:
    final topEvent = _discoverViewModel.events!.last;

    _lockedDirection = decision;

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
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _stopwatch.stop();
    _tiltRepository.stopListening();
    tutorialManager.dispose(); // TUTORIAL: Limpiar
    super.dispose();
  }
}