import 'dart:async';

import 'package:flutter/material.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import '../data/service_catalog.dart';
import '../models/comedor_menu.dart';
import '../models/gesture_snapshot.dart';
import 'cafeteria_category_selector.dart';
import 'comedor_background.dart';
import 'gesture_status_panel.dart';
import 'glass_card.dart';
import 'header.dart';
import 'live_clock_badge.dart';
import 'swipe_navigation_hint.dart';

class ComedorView extends StatefulWidget {
  final GestureSnapshot gestureSnapshot;
  final Stream<LeapEvent> leapEvents;
  final bool isActive;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onReturnToHome;
  final VoidCallback onMockReturnGesture;

  const ComedorView({
    super.key,
    required this.gestureSnapshot,
    required this.leapEvents,
    required this.isActive,
    required this.onPrevious,
    required this.onNext,
    required this.onReturnToHome,
    required this.onMockReturnGesture,
  });

  @override
  State<ComedorView> createState() => _ComedorViewState();
}

class _ComedorViewState extends State<ComedorView> {
  List<ComedorMenuCategory> _categories = const [];
  bool _isLoading = true;
  int _selectedCategoryIndex = 0;
  int _highlightedCategoryIndex = 0;
  int _highlightedProductIndex = 0;
  bool _isProductModalOpen = false;
  StreamSubscription<LeapEvent>? _leapSubscription;

  @override
  void initState() {
    super.initState();
    _loadMenu();
    _leapSubscription = widget.leapEvents.listen(_handleLeapEvent);
  }

  Future<void> _loadMenu() async {
    try {
      final loaded = await ComedorMenuRepository.loadFromAsset();
      if (!mounted) return;
      setState(() {
        _categories = loaded;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  void didUpdateWidget(covariant ComedorView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.leapEvents != widget.leapEvents) {
      _leapSubscription?.cancel();
      _leapSubscription = widget.leapEvents.listen(_handleLeapEvent);
    }
  }

  @override
  void dispose() {
    _leapSubscription?.cancel();
    super.dispose();
  }

  ComedorMenuCategory? get _activeCategory =>
      _categories.isEmpty ? null : _categories[_selectedCategoryIndex];

  void _selectCategoryByTitle(String title) {
    final idx = _categories.indexWhere((c) => c.title == title);
    if (idx < 0) return;
    setState(() {
      _selectedCategoryIndex = idx;
      _highlightedCategoryIndex = idx;
      _highlightedProductIndex = 0;
    });
  }

  Future<void> _openProductModal(ComedorProduct product, Color accentColor) async {
    if (_isProductModalOpen) return;
    _isProductModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFF0E182B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: accentColor.withValues(alpha: 0.45)),
          ),
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  product.imageAsset,
                  width: 48,
                  height: 48,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${product.formattedPrice} · ${product.calories}',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.description,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 14.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: product.allergens.isEmpty
                    ? [
                        Chip(
                          label: const Text('Sin alérgenos declarados'),
                          backgroundColor: Colors.green.withValues(alpha: 0.2),
                          labelStyle: const TextStyle(
                            color: Colors.greenAccent,
                            fontSize: 12,
                          ),
                        ),
                      ]
                    : product.allergens
                          .map(
                            (a) => Chip(
                              label: Text('Alérgeno: $a'),
                              backgroundColor: Colors.amber.withValues(alpha: 0.18),
                              labelStyle: const TextStyle(
                                color: Color(0xFFFFD54F),
                                fontSize: 12,
                              ),
                            ),
                          )
                          .toList(growable: false),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cerrar',
                style: TextStyle(color: accentColor, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    } finally {
      _isProductModalOpen = false;
    }
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || !widget.isActive || _categories.isEmpty) return;

    final products = _activeCategory?.products ?? const [];

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) return;

      final nextCat = (event.normalizedX * _categories.length)
          .floor()
          .clamp(0, _categories.length - 1);
      final nextProd = products.isEmpty
          ? 0
          : (event.normalizedY * products.length)
                .floor()
                .clamp(0, products.length - 1);

      if (_highlightedCategoryIndex != nextCat ||
          _highlightedProductIndex != nextProd) {
        setState(() {
          _highlightedCategoryIndex = nextCat;
          _highlightedProductIndex = nextProd;
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    if (_isProductModalOpen) {
      if (event.gesture == LeapGestureType.openHand ||
          event.gesture == LeapGestureType.closedFist ||
          event.gesture == LeapGestureType.swipeRight ||
          event.gesture == LeapGestureType.pinch) {
        Navigator.of(context).maybePop();
      }
      return;
    }

    final service = serviceCatalog.firstWhere((o) => o.id == 'cafeteria');

    switch (event.gesture) {
      case LeapGestureType.pinch:
      case LeapGestureType.closedFist:
        if (_highlightedCategoryIndex != _selectedCategoryIndex) {
          _selectCategoryByTitle(_categories[_highlightedCategoryIndex].title);
        } else if (products.isNotEmpty) {
          _openProductModal(
            products[_highlightedProductIndex.clamp(0, products.length - 1)],
            service.accentColor,
          );
        }
        break;
      case LeapGestureType.swipeLeft:
        final nextCat = (_selectedCategoryIndex + 1) % _categories.length;
        _selectCategoryByTitle(_categories[nextCat].title);
        break;
      case LeapGestureType.swipeUp:
        if (products.isNotEmpty) {
          setState(() {
            _highlightedProductIndex =
                (_highlightedProductIndex + 1) % products.length;
          });
        }
        break;
      case LeapGestureType.swipeDown:
        if (products.isNotEmpty) {
          setState(() {
            _highlightedProductIndex =
                (_highlightedProductIndex - 1 + products.length) % products.length;
          });
        }
        break;
      case LeapGestureType.swipeRight:
      case LeapGestureType.openHand:
        widget.onMockReturnGesture();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = serviceCatalog.firstWhere(
      (option) => option.id == 'cafeteria',
    );
    final activeCat = _activeCategory;

    return ComedorBackground(
      glowColor: service.accentColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            final horizontalPadding = (constraints.maxWidth * 0.055)
                .clamp(16.0, 24.0)
                .toDouble();
            final iconSize = compact ? 42.0 : 56.0;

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
                      TextButton.icon(
                        onPressed: widget.onReturnToHome,
                        icon: const Icon(Icons.arrow_back, size: 18),
                        label: const Text('Volver a servicios'),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                      const LiveClockBadge(),
                    ],
                  ),
                  Image.asset(
                    service.imageAsset,
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.contain,
                    semanticLabel: service.title,
                  ),
                  SizedBox(height: compact ? 1 : 4),
                  Header(
                    title: 'Comedor Universitario',
                    subtitle: activeCat?.description ?? service.description,
                    titleFontSize: compact ? 23 : 28,
                    subtitleFontSize: compact ? 12 : 13.5,
                  ),
                  SizedBox(height: compact ? 2 : 5),
                  SwipeNavigationHint(
                    onPrevious: widget.onPrevious,
                    onNext: widget.onNext,
                  ),
                  SizedBox(height: compact ? 2 : 6),
                  if (_categories.isNotEmpty)
                    CafeteriaCategorySelector(
                      categories: _categories
                          .map((c) => c.title)
                          .toList(growable: false),
                      selectedCategory: activeCat?.title,
                      highlightedCategory:
                          _categories[_highlightedCategoryIndex].title,
                      accentColor: service.accentColor,
                      onCategorySelected: _selectCategoryByTitle,
                    ),
                  SizedBox(height: compact ? 4 : 8),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFFC45C),
                            ),
                          )
                        : activeCat == null || activeCat.products.isEmpty
                        ? const Center(
                            child: Text(
                              'No hay productos disponibles en esta categoría.',
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            itemCount: activeCat.products.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final product = activeCat.products[index];
                              final isHighlighted =
                                  _highlightedProductIndex == index;
                              return GestureDetector(
                                onTap: () => _openProductModal(
                                  product,
                                  service.accentColor,
                                ),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(24),
                                    border: Border.all(
                                      color: isHighlighted
                                          ? service.accentColor
                                          : Colors.white.withValues(alpha: 0.14),
                                      width: isHighlighted ? 2.2 : 1,
                                    ),
                                  ),
                                  child: GlassCard(
                                    borderRadius: 23,
                                    blurSigma: 14,
                                    tintColor: const Color(0xFF0D1526),
                                    tintAlpha: 0.64,
                                    padding: const EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          child: Image.asset(
                                            product.imageAsset,
                                            width: 60,
                                            height: 60,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                product.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15.5,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 3),
                                              Text(
                                                product.description,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.8),
                                                  fontSize: 12.5,
                                                  height: 1.3,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                product.allergens.isEmpty
                                                    ? '${product.calories} · Sin alérgenos'
                                                    : '${product.calories} · Alérgenos: ${product.allergens.join(', ')}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: service.accentColor
                                                      .withValues(alpha: 0.9),
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: service.accentColor
                                                .withValues(alpha: 0.2),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                            border: Border.all(
                                              color: service.accentColor
                                                  .withValues(alpha: 0.5),
                                            ),
                                          ),
                                          child: Text(
                                            product.formattedPrice,
                                            style: TextStyle(
                                              color: service.accentColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  GestureStatusPanel(
                    snapshot: widget.gestureSnapshot,
                    showPreview: false,
                    onMockReturnGesture: widget.onMockReturnGesture,
                    returnGestureLabel: 'Simular gesto para volver',
                    returnGestureTooltip:
                        'Simular gesto Leap Motion para volver a servicios',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}