import 'dart:async';

import 'package:flutter/material.dart';

import '../../input/leap_event.dart';
import '../data/cafeteria_categories.dart';
import '../models/gesture_snapshot.dart';
import 'cafeteria_category_selector.dart';
import 'cafeteria_category_view.dart';
import 'comedor_background.dart';
import 'gesture_status_panel.dart';
import 'swipe_navigation_hint.dart';

class ComedorView extends StatefulWidget {
  final GestureSnapshot gestureSnapshot;
  final Stream<LeapEvent>? leapEvents;
  final bool isActive;
  final ValueChanged<String>? onGestureLabel;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ComedorView({
    super.key,
    required this.gestureSnapshot,
    this.leapEvents,
    this.isActive = true,
    this.onGestureLabel,
    required this.onPrevious,
    required this.onNext,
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
    final selectedCategory = _selectedCategory;

    return ComedorBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            final horizontalPadding = (constraints.maxWidth * 0.055)
                .clamp(16.0, 24.0)
                .toDouble();
            final previewHeight = (constraints.maxHeight * 0.18)
                .clamp(84.0, 148.0)
                .toDouble();
            final headerIconSize = compact ? 48.0 : 66.0;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                compact ? 6 : 16,
                horizontalPadding,
                compact ? 8 : 14,
              ),
              child: Column(
                children: [
                  Image.asset(
                    'lib/miscellaneous/assets/service_cafeteria.png',
                    width: headerIconSize,
                    height: headerIconSize,
                    fit: BoxFit.contain,
                    semanticLabel: 'Cafetería',
                  ),
                  SizedBox(height: compact ? 1 : 5),
                  Text(
                    'Cafeteria',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 27 : 32,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                    ),
                  ),
                  SizedBox(height: compact ? 1 : 3),
                  Text(
                    'Pide tu comida aquí',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 13 : 15,
                      letterSpacing: 0.4,
                    ),
                  ),
                  SizedBox(height: compact ? 2 : 8),
                  SwipeNavigationHint(
                    onPrevious: widget.onPrevious,
                    onNext: widget.onNext,
                  ),
                  SizedBox(height: compact ? 2 : 8),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: SizedBox.expand(
                        key: ValueKey(selectedCategory),
                        child: selectedCategory == null
                            ? _buildCategoryList()
                            : CafeteriaCategoryView(
                                category: selectedCategory,
                                categories: cafeteriaCategories,
                                onCategorySelected: _showCategory,
                                onBack: _returnToCategories,
                              ),
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 4 : 10),
                  GestureStatusPanel(
                    snapshot: _gestureSnapshot,
                    previewHeight: previewHeight,
                    onMockReturnGesture: selectedCategory == null
                        ? null
                        : _simulateReturnGesture,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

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
