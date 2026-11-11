import 'dart:async';
import 'package:flutter/material.dart';
import 'package:npi/data/repositories/tilt_sensor/tilt_repository.dart';
import 'package:npi/data/repositories/tilt_sensor/tilt_repository_impl.dart';
import 'package:npi/domain/models/swipe_state.dart';
import 'package:npi/domain/use_cases/events/process_pan_use_case.dart';
import 'package:npi/domain/use_cases/events/process_tilt_use_case.dart';
import 'package:npi/ui/events/view_models/discover_events_view_model.dart';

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

  SwipeState _swipeState = SwipeState.initial();

  bool _isProcessingSwipe = false;
  bool _isDragging = false;
  bool _isSnappingBack = false;

  double get dragOffset => _swipeState.dragOffset;
  double get swipeProgress => _swipeState.progress;
  bool get isProcessingSwipe => _isProcessingSwipe;
  bool get isSnappingBack => _isSnappingBack;

  // Ayudante interno para saber si hay cartas disponibles en el source of truth
  bool get _hasEvents => (_discoverViewModel.events ?? []).isNotEmpty;

  void _initSensor() {
    if (!_tiltRepository.isSupported) return;

    _tiltRepository.startListening(
      onTiltUpdate: (normalizedX, isVertical) {
        // Bloqueamos si estamos animando, arrastrando o si NO hay eventos en DiscoverEventsViewModel
        if (_isProcessingSwipe || _isDragging || _isSnappingBack || !_hasEvents) {
          return;
        }

        _swipeState = _processTiltUseCase.execute(
          currentState: _swipeState,
          normalizedX: normalizedX,
          isVertical: isVertical,
        );
        notifyListeners();

        if (_swipeState.decision != SwipeDecision.none) {
          _executeSwipe(_swipeState.decision);
        }
      },
    );
  }

  void handlePanStart(DragStartDetails details) {
    if (_isProcessingSwipe) return;
    _isDragging = true;
    _isSnappingBack = false;
    notifyListeners();
  }

    void handlePanUpdate(DragUpdateDetails details, double screenWidth) {
    if (_isProcessingSwipe) return;
    _isDragging = true;

    final double currentRatio = (_swipeState.dragOffset + details.delta.dx) / screenWidth;

    _swipeState = _processPanUseCase.updateDrag(
      currentState: _swipeState,
      deltaX: details.delta.dx,
      dragRatio: currentRatio,
    );
    notifyListeners();
  }

  void handlePanEnd(DragEndDetails details, double screenWidth) {
    if (_isProcessingSwipe || !_isDragging) return;

    final double currentRatio = _swipeState.dragOffset / screenWidth;

    _swipeState = _processPanUseCase.evaluateEnd(
      currentState: _swipeState,
      velocityX: details.velocity.pixelsPerSecond.dx,
      currentDragRatio: currentRatio,
    );

    _isDragging = false;

    if (_swipeState.decision != SwipeDecision.none) {
      _executeSwipe(_swipeState.decision);
    } else {
      _triggerSnapBack();
    }
  }

void _triggerSnapBack() {
  _isSnappingBack = true;
  _swipeState = SwipeState.initial(); // Resetea dragOffset a 0.0
  notifyListeners();

  // Tiempo que dura la animación easeOut del AnimatedContainer
  Future.delayed(const Duration(milliseconds: 200), () {
    _isSnappingBack = false;
    notifyListeners();
  });
}

void _executeSwipe(SwipeDecision decision) {
  if (!_hasEvents) return;

  _isProcessingSwipe = true;
  final topEvent = _discoverViewModel.events!.last;

  // Calculamos una distancia de salida suficiente para sacarla de la pantalla

  _swipeState = _swipeState.copyWith(
    progress: decision == SwipeDecision.save ? 1.0 : -1.0,
  );
  notifyListeners();

  // Esperamos a que la animación de salida termine antes de remover el evento
  Future.delayed(const Duration(milliseconds: 200), () {
    if (decision == SwipeDecision.save) {
      _discoverViewModel.saveEvent(topEvent);
    } else {
      _discoverViewModel.discardEvent(topEvent);
    }

    _swipeState = SwipeState.initial();
    _isProcessingSwipe = false;
    notifyListeners();
  });
}

  @override
  void dispose() {
    _tiltRepository.stopListening();
    super.dispose();
  }
}