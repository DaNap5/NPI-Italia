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
    this.onPrevious,
    this.onNext,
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
  int? _highlightedCategoryIndex;
  int? _highlightedProductIndex;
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
      _highlightedProductIndex = null;
    });
  }

  Future<void> _openProductModal(
    ComedorProduct product,
    Color accentColor,
  ) async {
    if (_isProductModalOpen) return;
    _isProductModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFF0B1426),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: accentColor, width: 1.6),
          ),
          title: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  product.imageAsset,
                  width: 52,
                  height: 52,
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
                        fontSize: 17.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${product.formattedPrice} · ${product.calories}',
                      style: const TextStyle(
                        color: Color(0xFFFFD54F),
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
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
                style: const TextStyle(
                  color: Color(0xFFF1F5F9),
                  fontSize: 14.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: product.allergens.isEmpty
                    ? const [
                        _HighContrastBadge(
                          icon: Icons.check_circle_outline_rounded,
                          label: 'Sin alérgenos declarados',
                          backgroundColor: Color(0xFF06291A),
                          borderColor: Color(0xFF00E676),
                          foregroundColor: Color(0xFFB9F6CA),
                        ),
                      ]
                    : product.allergens
                        .map(
                          (a) => _HighContrastBadge(
                            icon: Icons.warning_amber_rounded,
                            label: 'Alérgeno: $a',
                            backgroundColor: const Color(0xFF2B1D04),
                            borderColor: const Color(0xFFFFCA28),
                            foregroundColor: const Color(0xFFFFECB3),
                          ),
                        )
                        .toList(growable: false),
              ),
            ],
          ),
          actions: [
            _SubtleDialogButton(
              label: 'Cerrar',
              accentColor: accentColor,
              onPressed: () => Navigator.of(dialogContext).pop(),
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
      if (!event.isHandDetected) {
        if (_highlightedCategoryIndex != null ||
            _highlightedProductIndex != null) {
          setState(() {
            _highlightedCategoryIndex = null;
            _highlightedProductIndex = null;
          });
        }
        return;
      }

      final nextCat = (event.normalizedX * _categories.length)
          .floor()
          .clamp(0, _categories.length - 1);
      final nextProd = products.isEmpty
          ? null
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
        final hoveredCat = _highlightedCategoryIndex;
        if (hoveredCat != null && hoveredCat != _selectedCategoryIndex) {
          _selectCategoryByTitle(_categories[hoveredCat].title);
        } else if (_highlightedProductIndex != null && products.isNotEmpty) {
          _openProductModal(
            products[_highlightedProductIndex!.clamp(0, products.length - 1)],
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
            final current = _highlightedProductIndex ?? -1;
            _highlightedProductIndex = (current + 1) % products.length;
          });
        }
        break;
      case LeapGestureType.swipeDown:
        if (products.isNotEmpty) {
          setState(() {
            final current = _highlightedProductIndex ?? 0;
            _highlightedProductIndex =
                (current - 1 + products.length) % products.length;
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
                      _BackToServicesButton(onPressed: widget.onReturnToHome),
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
                  SizedBox(height: compact ? 4 : 8),
                  if (_categories.isNotEmpty)
                    CafeteriaCategorySelector(
                      categories: _categories
                          .map((c) => c.title)
                          .toList(growable: false),
                      selectedCategory: activeCat?.title,
                      highlightedCategory: _highlightedCategoryIndex == null
                          ? null
                          : _categories[_highlightedCategoryIndex!].title,
                      accentColor: service.accentColor,
                      onCategorySelected: _selectCategoryByTitle,
                    ),
                  SizedBox(height: compact ? 6 : 10),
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
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                itemCount: activeCat.products.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 10),
                                itemBuilder: (context, index) {
                                  final product = activeCat.products[index];
                                  return _HoverableProductCard(
                                    product: product,
                                    accentColor: service.accentColor,
                                    isHighlighted:
                                        _highlightedProductIndex == index,
                                    onTap: () => _openProductModal(
                                      product,
                                      service.accentColor,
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

class _HoverableProductCard extends StatefulWidget {
  final ComedorProduct product;
  final Color accentColor;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _HoverableProductCard({
    required this.product,
    required this.accentColor,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  State<_HoverableProductCard> createState() => _HoverableProductCardState();
}

class _HoverableProductCardState extends State<_HoverableProductCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = _isHovered || widget.isHighlighted;
    final radius = BorderRadius.circular(24);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(
            color: isSelected
                ? widget.accentColor
                : Colors.white.withValues(alpha: 0.20),
            width: isSelected ? 1.8 : 1.1,
          ),
        ),
        child: GlassCard(
          borderRadius: 23,
          blurSigma: 14,
          tintColor: const Color(0xFF08101E),
          tintAlpha: isSelected ? 0.86 : 0.78,
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              splashColor: widget.accentColor.withValues(alpha: 0.20),
              highlightColor: widget.accentColor.withValues(alpha: 0.12),
              onTap: widget.onTap,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        widget.product.imageAsset,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.product.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFE2E8F0),
                              fontSize: 12.5,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.product.allergens.isEmpty
                                ? '${widget.product.calories} · Sin alérgenos'
                                : '${widget.product.calories} · Alérgenos: ${widget.product.allergens.join(', ')}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFE082),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2B1D04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFFCA28),
                          width: 1.4,
                        ),
                      ),
                      child: Text(
                        widget.product.formattedPrice,
                        style: const TextStyle(
                          color: Color(0xFFFFECB3),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HighContrastBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color borderColor;
  final Color foregroundColor;

  const _HighContrastBadge({
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.borderColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: borderColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor,
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _BackToServicesButton extends StatefulWidget {
  final VoidCallback onPressed;

  const _BackToServicesButton({required this.onPressed});

  @override
  State<_BackToServicesButton> createState() => _BackToServicesButtonState();
}

class _BackToServicesButtonState extends State<_BackToServicesButton> {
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

class _SubtleDialogButton extends StatefulWidget {
  final String label;
  final Color accentColor;
  final VoidCallback onPressed;

  const _SubtleDialogButton({
    required this.label,
    required this.accentColor,
    required this.onPressed,
  });

  @override
  State<_SubtleDialogButton> createState() => _SubtleDialogButtonState();
}

class _SubtleDialogButtonState extends State<_SubtleDialogButton> {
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
              ? Color.alphaBlend(
                  Colors.black.withValues(alpha: 0.14),
                  widget.accentColor,
                )
              : widget.accentColor,
          borderRadius: BorderRadius.circular(14),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          child: Text(
            widget.label,
            style: const TextStyle(
              color: Color(0xFF08101E),
              fontWeight: FontWeight.w800,
              fontSize: 14.5,
            ),
          ),
        ),
      ),
    );
  }
}
