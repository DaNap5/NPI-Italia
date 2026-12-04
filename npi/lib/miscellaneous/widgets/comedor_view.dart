// Miscellanea visualizza le categorie del Comedor usando la vista condivisa delle sezioni.
// Questo adattatore mantiene la navigazione e le etichette specifiche della Cafeteria.
﻿import 'dart:async';

import 'package:flutter/material.dart';

import '../../input/leap_event.dart';
import '../data/cafeteria_categories.dart';
import '../data/service_catalog.dart';
import '../models/gesture_snapshot.dart';
import 'service_section_view.dart';

class ComedorView extends StatelessWidget {
  final GestureSnapshot gestureSnapshot;
  final Stream<LeapEvent>? leapEvents;
  final bool isActive;
  final ValueChanged<String>? onGestureLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onReturnToHome;
  final VoidCallback onMockReturnGesture;

  const ComedorView({
    super.key,
    required this.gestureSnapshot,
    this.leapEvents,
    this.isActive = true,
    this.onGestureLabel,
    required this.onPrevious,
    required this.onNext,
    required this.onReturnToHome,
    required this.onMockReturnGesture,
  });

  @override
  State<ComedorView> createState() => _ComedorViewState();
}

class _ComedorViewState extends State<ComedorView> {
  String? _selectedCategory;
  int _highlightedCategoryIndex = 0;
  late GestureSnapshot _gestureSnapshot;
  StreamSubscription<LeapEvent>? _leapSub;

  @override
  void initState() {
    super.initState();
    _gestureSnapshot = widget.gestureSnapshot;
    _leapSub = widget.leapEvents?.listen(_handleLeapEvent);
  }

  @override
  void didUpdateWidget(covariant ComedorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gestureSnapshot != widget.gestureSnapshot) {
      _gestureSnapshot = widget.gestureSnapshot;
    }
    if (oldWidget.leapEvents != widget.leapEvents) {
      _leapSub?.cancel();
      _leapSub = widget.leapEvents?.listen(_handleLeapEvent);
    }
  }

  @override
  void dispose() {
    _leapSub?.cancel();
    super.dispose();
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || !widget.isActive) return;

    if (event is LeapHandTracking) {
      if (event.isHandDetected && cafeteriaCategories.isNotEmpty) {
        final idx = (event.normalizedX * cafeteriaCategories.length)
            .floor()
            .clamp(0, cafeteriaCategories.length - 1);
        if (_highlightedCategoryIndex != idx) {
          setState(() => _highlightedCategoryIndex = idx);
        }
      }
      return;
    }

    if (event is LeapGestureDetected) {
      switch (event.gesture) {
        case LeapGestureType.pinch:
        case LeapGestureType.closedFist:
          if (_selectedCategory == null) {
            _showCategory(cafeteriaCategories[_highlightedCategoryIndex]);
          } else {
            _cycleCategory(1);
          }
          break;

        case LeapGestureType.swipeLeft:
        case LeapGestureType.swipeUp:
          if (_selectedCategory == null) {
            _showCategory(cafeteriaCategories[_highlightedCategoryIndex]);
          } else {
            _cycleCategory(1);
          }
          break;

        case LeapGestureType.swipeDown:
          if (_selectedCategory != null) {
            _cycleCategory(-1);
          }
          break;

        case LeapGestureType.swipeRight:
        case LeapGestureType.openHand:
          if (_selectedCategory != null) {
            _returnToCategories();
            widget.onGestureLabel?.call('Gesto de regreso');
          } else {
            widget.onPrevious?.call();
          }
          break;
      }
    }
  }

  void _cycleCategory(int delta) {
    if (cafeteriaCategories.isEmpty) return;
    final currentIdx = _selectedCategory == null
        ? _highlightedCategoryIndex
        : cafeteriaCategories.indexOf(_selectedCategory!);
    final nextIdx =
        (currentIdx + delta + cafeteriaCategories.length) %
            cafeteriaCategories.length;
    _showCategory(cafeteriaCategories[nextIdx]);
  }

  void _showCategory(String category) {
    setState(() {
      _gestureSnapshot = widget.gestureSnapshot;
      _selectedCategory = category;
    });
  }

  void _returnToCategories() {
    setState(() => _selectedCategory = null);
  }

  void _simulateReturnGesture() {
    setState(() {
      _gestureSnapshot = GestureSnapshot.returnGestureMock;
      _selectedCategory = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final service = serviceCatalog.firstWhere(
      (option) => option.id == 'cafeteria',
    );

    return ServiceSectionView(
      key: const ValueKey('cafeteria-section'),
      service: service,
      categories: cafeteriaCategories,
      gestureSnapshot: gestureSnapshot,
      onPrevious: onPrevious,
      onNext: onNext,
      onReturnToHome: onReturnToHome,
      onMockReturnGesture: onMockReturnGesture,
      returnGestureLabel: 'Simular gesto para volver',
      returnGestureTooltip:
          'Simular gesto Leap Motion para volver a servicios',
  Widget _buildCategoryList() {
    final highlighted = cafeteriaCategories.isEmpty
        ? null
        : cafeteriaCategories[_highlightedCategoryIndex];

    return Column(
      children: [
        CafeteriaCategorySelector(
          categories: cafeteriaCategories,
          selectedCategory: highlighted,
          onCategorySelected: _showCategory,
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(34),
              border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
            ),
            child: const Center(
              child: Text(
                'Selecciona una categoría para ver el menú.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
