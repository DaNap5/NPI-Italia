import 'dart:async';

import 'package:flutter/material.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import '../models/gesture_snapshot.dart';
import '../models/service_option.dart';
import '../models/service_section_category.dart';
import 'cafeteria_category_selector.dart';
import 'cafeteria_category_view.dart';
import 'comedor_background.dart';
import 'gesture_status_panel.dart';
import 'header.dart';
import 'live_clock_badge.dart';

class ServiceSectionView extends StatefulWidget {
  final ServiceOption service;
  final List<ServiceSectionCategory> categories;
  final GestureSnapshot gestureSnapshot;
  final Stream<LeapEvent>? leapEvents;
  final bool isActive;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onReturnToHome;
  final VoidCallback onMockReturnGesture;
  final String returnGestureLabel;
  final String returnGestureTooltip;

  const ServiceSectionView({
    super.key,
    required this.service,
    required this.categories,
    required this.gestureSnapshot,
    this.leapEvents,
    this.isActive = true,
    this.onPrevious,
    this.onNext,
    required this.onReturnToHome,
    required this.onMockReturnGesture,
    this.returnGestureLabel = 'Simular regreso al inicio',
    this.returnGestureTooltip =
        'Simular gesto Leap Motion para volver a servicios',
  }) : assert(categories.length > 0);

  @override
  State<ServiceSectionView> createState() => _ServiceSectionViewState();
}

class _ServiceSectionViewState extends State<ServiceSectionView> {
  late ServiceSectionCategory _selectedCategory;
  int? _highlightedCategoryIndex;
  StreamSubscription<LeapEvent>? _leapSubscription;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categories.first;
    _highlightedCategoryIndex = null;
    _subscribeToLeapEvents();
  }

  @override
  void didUpdateWidget(covariant ServiceSectionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service.id != widget.service.id) {
      _selectedCategory = widget.categories.first;
      _highlightedCategoryIndex = null;
    }
    if (oldWidget.leapEvents != widget.leapEvents) {
      _leapSubscription?.cancel();
      _subscribeToLeapEvents();
    }
  }

  @override
  void dispose() {
    _leapSubscription?.cancel();
    super.dispose();
  }

  void _subscribeToLeapEvents() {
    _leapSubscription = widget.leapEvents?.listen(_handleLeapEvent);
  }

  @override
  Widget build(BuildContext context) {
    return ComedorBackground(
      glowColor: widget.service.accentColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            final horizontalPadding = (constraints.maxWidth * 0.055)
                .clamp(16.0, 24.0)
                .toDouble();
            final iconSize = compact ? 48.0 : 64.0;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                compact ? 4 : 12,
                horizontalPadding,
                compact ? 6 : 12,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _SectionBackButton(onPressed: widget.onReturnToHome),
                      const LiveClockBadge(),
                    ],
                  ),
                  Image.asset(
                    widget.service.imageAsset,
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.contain,
                    semanticLabel: widget.service.title,
                  ),
                  SizedBox(height: compact ? 1 : 4),
                  Header(
                    title: widget.service.title,
                    subtitle: widget.service.description,
                    titleFontSize: compact ? 25 : 31,
                    subtitleFontSize: compact ? 12 : 14,
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  CafeteriaCategorySelector(
                    categories: widget.categories
                        .map((category) => category.title)
                        .toList(growable: false),
                    selectedCategory: _selectedCategory.title,
                    highlightedCategory: _highlightedCategoryIndex == null
                        ? null
                        : widget.categories[_highlightedCategoryIndex!].title,
                    accentColor: widget.service.accentColor,
                    onCategorySelected: _selectCategory,
                  ),
                  SizedBox(height: compact ? 6 : 10),
                  Expanded(
                    child: CafeteriaCategoryView(
                      category: _selectedCategory,
                      accentColor: widget.service.accentColor,
                      compact: compact,
                    ),
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  GestureStatusPanel(
                    snapshot: widget.gestureSnapshot,
                    showPreview: false,
                    onMockReturnGesture: widget.onMockReturnGesture,
                    returnGestureLabel: widget.returnGestureLabel,
                    returnGestureTooltip: widget.returnGestureTooltip,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  void _selectCategory(String title) {
    final selectedIndex = widget.categories.indexWhere(
      (category) => category.title == title,
    );
    if (selectedIndex < 0) return;

    setState(() {
      _selectedCategory = widget.categories[selectedIndex];
    });
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || !widget.isActive || widget.categories.isEmpty) return;

    if (event is LeapHandTracking) {
      final nextIndex = event.isHandDetected
          ? (event.normalizedX * widget.categories.length)
              .floor()
              .clamp(0, widget.categories.length - 1)
          : null;
      if (_highlightedCategoryIndex != nextIndex) {
        setState(() => _highlightedCategoryIndex = nextIndex);
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.pinch:
      case LeapGestureType.closedFist:
        final hoveredIndex = _highlightedCategoryIndex;
        if (hoveredIndex != null) {
          _selectCategory(widget.categories[hoveredIndex].title);
        }
        break;
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeUp:
        _cycleCategory(1);
        break;
      case LeapGestureType.swipeDown:
        _cycleCategory(-1);
        break;
      case LeapGestureType.swipeRight:
      case LeapGestureType.openHand:
        widget.onMockReturnGesture();
        break;
    }
  }

  void _cycleCategory(int delta) {
    final baseIndex = _highlightedCategoryIndex ??
        widget.categories.indexOf(_selectedCategory);
    final nextIndex =
        (baseIndex + delta + widget.categories.length) %
            widget.categories.length;
    _selectCategory(widget.categories[nextIndex].title);
  }
}

class _SectionBackButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _SectionBackButton({required this.onPressed});

  @override
  State<_SectionBackButton> createState() => _SectionBackButtonState();
}

class _SectionBackButtonState extends State<_SectionBackButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: _isHovered
              ? const Color(0xCC16233B)
              : const Color(0x9908101E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered
                ? Colors.white.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.30),
            width: 1.3,
          ),
        ),
        child: TextButton.icon(
          onPressed: widget.onPressed,
          icon: const Icon(Icons.arrow_back, size: 18),
          label: const Text(
            'Volver a servicios',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            visualDensity: VisualDensity.compact,
          ),
        ),
      ),
    );
  }
}
