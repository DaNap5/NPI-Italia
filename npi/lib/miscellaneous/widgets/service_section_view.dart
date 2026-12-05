// Miscellanea visualizza contenuti informativi per Asistencia, Transporte e Deporte.
// Questa vista riusa sfondo, navigazione e pannello gesture per le sezioni di servizio.
import 'dart:async';

import 'package:flutter/material.dart';

import '../input/leap_event.dart';
import '../models/gesture_snapshot.dart';
import '../models/service_option.dart';
import '../models/service_section_category.dart';
import 'cafeteria_category_selector.dart';
import 'cafeteria_category_view.dart';
import 'comedor_background.dart';
import 'gesture_status_panel.dart';
import 'header.dart';
import 'swipe_navigation_hint.dart';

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
    required this.onPrevious,
    required this.onNext,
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
  late int _highlightedCategoryIndex;
  int _contentPageIndex = 0;
  StreamSubscription<LeapEvent>? _leapSubscription;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categories.first;
    _highlightedCategoryIndex = 0;
    _subscribeToLeapEvents();
  }

  @override
  void didUpdateWidget(covariant ServiceSectionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service.id != widget.service.id) {
      _selectedCategory = widget.categories.first;
      _highlightedCategoryIndex = 0;
      _contentPageIndex = 0;
    } else if (oldWidget.categories != widget.categories) {
      _selectedCategory = widget.categories.first;
      _highlightedCategoryIndex = 0;
      _contentPageIndex = 0;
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: widget.onReturnToHome,
                      icon: const Icon(Icons.arrow_back, size: 18),
                      label: const Text('Volver a servicios'),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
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
                  SizedBox(height: compact ? 1 : 5),
                  SwipeNavigationHint(
                    onPrevious: widget.onPrevious,
                    onNext: widget.onNext,
                  ),
                  SizedBox(height: compact ? 2 : 6),
                  CafeteriaCategorySelector(
                    categories: widget.categories
                        .map((category) => category.title)
                        .toList(growable: false),
                    selectedCategory: _selectedCategory.title,
                    highlightedCategory:
                        widget.categories[_highlightedCategoryIndex].title,
                    accentColor: widget.service.accentColor,
                    onCategorySelected: _selectCategory,
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  Expanded(
                    child: CafeteriaCategoryView(
                      category: _selectedCategory,
                      accentColor: widget.service.accentColor,
                      compact: compact,
                      pageIndex: _contentPageIndex,
                      onPageChanged: _setContentPage,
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
      _highlightedCategoryIndex = selectedIndex;
      _contentPageIndex = 0;
    });
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || !widget.isActive || widget.categories.isEmpty) return;

    if (event is LeapHandTracking) {
      final nextIndex = event.isHandDetected
          ? (event.normalizedX * widget.categories.length)
                .floor()
                .clamp(0, widget.categories.length - 1)
          : widget.categories.indexOf(_selectedCategory);
      if (_highlightedCategoryIndex != nextIndex) {
        setState(() => _highlightedCategoryIndex = nextIndex);
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.pinch:
        if (_contentPageCount > 1) {
          _moveContentPage(1);
        } else {
          _selectCategory(
            widget.categories[_highlightedCategoryIndex].title,
          );
        }
        break;
      case LeapGestureType.swipeLeft:
        _cycleCategory(-1);
        break;
      case LeapGestureType.swipeRight:
        _cycleCategory(1);
        break;
      case LeapGestureType.swipeUp:
        widget.onNext?.call();
        break;
      case LeapGestureType.swipeDown:
        widget.onPrevious?.call();
        break;
      case LeapGestureType.tiltUp:
        _moveContentPage(1);
        break;
      case LeapGestureType.tiltDown:
        _moveContentPage(-1);
        break;
      case LeapGestureType.closedFist:
        widget.onReturnToHome();
        break;
      case LeapGestureType.openHand:
        break;
    }
  }

  void _cycleCategory(int delta) {
    final nextIndex =
        (widget.categories.indexOf(_selectedCategory) +
            delta +
            widget.categories.length) %
        widget.categories.length;
    _selectCategory(widget.categories[nextIndex].title);
  }

  void _moveContentPage(int delta) {
    final pageCount = _contentPageCount;
    if (pageCount <= 1) return;

    setState(() {
      _contentPageIndex = (_contentPageIndex + delta + pageCount) % pageCount;
    });
  }

  void _setContentPage(int pageIndex) {
    final pageCount = _contentPageCount;
    if (pageCount <= 1) return;

    setState(() {
      _contentPageIndex = pageIndex.clamp(0, pageCount - 1);
    });
  }

  int get _contentPageCount =>
      (_selectedCategory.contentItems.length /
              CafeteriaCategoryView.itemsPerPage)
          .ceil();
}
