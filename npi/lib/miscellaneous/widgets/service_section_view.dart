import 'dart:async';

import 'package:flutter/material.dart';

import '../input/leap_event.dart';
import 'package:npi/miscellaneous/input/leap_event.dart';
import '../data/service_section_catalog.dart';
import '../models/gesture_snapshot.dart';
import '../models/service_option.dart';
import '../models/service_section_category.dart';
import 'cafeteria_category_selector.dart';
import 'cafeteria_category_view.dart';
import 'comedor_background.dart';
import 'gesture_status_panel.dart';
import 'glass_card.dart';
import 'header.dart';
import 'live_clock_badge.dart';
import 'service_item_qr_dialog.dart';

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
  late int _highlightedCategoryIndex;
  int _contentPageIndex = 0;
  late List<ServiceSectionCategory> _categories;
  int _selectedCategoryIndex = 0;
  int? _highlightedCategoryIndex;
  int? _highlightedItemIndex;
  bool _isModalOpen = false;
  StreamSubscription<LeapEvent>? _leapSubscription;

  @override
  void initState() {
    super.initState();
    _categories = widget.categories;
    _loadCategoriesFromJson();
    _subscribeToLeapEvents();
  }

  Future<void> _loadCategoriesFromJson() async {
    try {
      final loaded = await ServiceSectionRepository.loadFromAsset();
      final sectionCategories = findCategoriesForService(loaded, widget.service.id);
      if (!mounted ||
          sectionCategories == null ||
          sectionCategories.isEmpty) {
        return;
      }
      setState(() {
        _categories = sectionCategories;
        if (_selectedCategoryIndex >= _categories.length) {
          _selectedCategoryIndex = 0;
        }
      });
    } catch (_) {
      // Mantiene las categorías iniciales si el asset no está disponible en test
    }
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
      _categories = widget.categories;
      _selectedCategoryIndex = 0;
      _highlightedCategoryIndex = null;
      _highlightedItemIndex = null;
      _loadCategoriesFromJson();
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

  ServiceSectionCategory get _activeCategory =>
      _categories[_selectedCategoryIndex.clamp(0, _categories.length - 1)];

  Future<void> _openItemModal(ServiceSectionItem item) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => ServiceItemQrDialog(
          serviceTitle: widget.service.title,
          categoryTitle: _activeCategory.title,
          item: item,
          accentColor: widget.service.accentColor,
          leapEvents: widget.leapEvents,
        ),
      );
    } finally {
      _isModalOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final activeCat = _activeCategory;
    final items = activeCat.items;

    return ComedorBackground(
      glowColor: widget.service.accentColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            final horizontalPadding = (constraints.maxWidth * 0.055)
                .clamp(16.0, 24.0)
                .toDouble();
            final iconSize = compact ? 44.0 : 58.0;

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
                    subtitle: activeCat.description,
                    titleFontSize: compact ? 23 : 29,
                    subtitleFontSize: compact ? 12 : 13.5,
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  CafeteriaCategorySelector(
                    categories: _categories
                        .map((category) => category.title)
                        .toList(growable: false),
                    selectedCategory: activeCat.title,
                    highlightedCategory: _highlightedCategoryIndex == null
                        ? null
                        : _categories[_highlightedCategoryIndex!].title,
                    accentColor: widget.service.accentColor,
                    onCategorySelected: _selectCategory,
                  ),
                  SizedBox(height: compact ? 6 : 10),
                  Expanded(
                    child: CafeteriaCategoryView(
                      category: _selectedCategory,
                      accentColor: widget.service.accentColor,
                      compact: compact,
                      pageIndex: _contentPageIndex,
                      onPageChanged: _setContentPage,
                    ),
                    child: items.isEmpty
                        ? CafeteriaCategoryView(
                            category: activeCat,
                            accentColor: widget.service.accentColor,
                            compact: compact,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            itemCount: items.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              final item = items[index];
                              return _HoverableSectionItemCard(
                                item: item,
                                accentColor: widget.service.accentColor,
                                isHighlighted: _highlightedItemIndex == index,
                                onTap: () => _openItemModal(item),
                              );
                            },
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
    final selectedIndex = _categories.indexWhere(
      (category) => category.title == title,
    );
    if (selectedIndex < 0) return;

    setState(() {
      _selectedCategory = widget.categories[selectedIndex];
      _highlightedCategoryIndex = selectedIndex;
      _contentPageIndex = 0;
      _selectedCategoryIndex = selectedIndex;
      _highlightedItemIndex = null;
    });
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted ||
        !widget.isActive ||
        _categories.isEmpty ||
        _isModalOpen) {
      return;
    }

    final items = _activeCategory.items;

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        if (_highlightedCategoryIndex != null ||
            _highlightedItemIndex != null) {
          setState(() {
            _highlightedCategoryIndex = null;
            _highlightedItemIndex = null;
          });
        }
        return;
      }

      final nextCat = (event.normalizedX * _categories.length)
          .floor()
          .clamp(0, _categories.length - 1);
      final nextItem = items.isEmpty
          ? null
          : (event.normalizedY * items.length)
              .floor()
              .clamp(0, items.length - 1);

      if (_highlightedCategoryIndex != nextCat ||
          _highlightedItemIndex != nextItem) {
        setState(() {
          _highlightedCategoryIndex = nextCat;
          _highlightedItemIndex = nextItem;
        });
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
      case LeapGestureType.closedFist:
        final hoveredCat = _highlightedCategoryIndex;
        if (hoveredCat != null && hoveredCat != _selectedCategoryIndex) {
          _selectCategory(_categories[hoveredCat].title);
        } else if (_highlightedItemIndex != null && items.isNotEmpty) {
          _openItemModal(
            items[_highlightedItemIndex!.clamp(0, items.length - 1)],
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
        _cycleCategory(1);
        break;
      case LeapGestureType.swipeUp:
        if (items.isNotEmpty) {
          setState(() {
            final current = _highlightedItemIndex ?? -1;
            _highlightedItemIndex = (current + 1) % items.length;
          });
        }
        break;
      case LeapGestureType.swipeDown:
        if (items.isNotEmpty) {
          setState(() {
            final current = _highlightedItemIndex ?? 0;
            _highlightedItemIndex =
                (current - 1 + items.length) % items.length;
          });
        }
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
        (_selectedCategoryIndex + delta + _categories.length) %
            _categories.length;
    _selectCategory(_categories[nextIndex].title);
  }
}

class _HoverableSectionItemCard extends StatefulWidget {
  final ServiceSectionItem item;
  final Color accentColor;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _HoverableSectionItemCard({
    required this.item,
    required this.accentColor,
    required this.isHighlighted,
    required this.onTap,
  });

  @override
  State<_HoverableSectionItemCard> createState() =>
      _HoverableSectionItemCardState();
}

class _HoverableSectionItemCardState extends State<_HoverableSectionItemCard> {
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
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: widget.accentColor.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                          color: widget.accentColor.withValues(alpha: 0.65),
                          width: 1.3,
                        ),
                      ),
                      child: Icon(
                        widget.item.icon,
                        color: widget.accentColor,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.title,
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
                            widget.item.subtitle,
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
                            '${widget.item.schedule} · ${widget.item.location}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: widget.accentColor,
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
                        color: const Color(0xFF111C33),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: widget.accentColor.withValues(alpha: 0.75),
                          width: 1.3,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.item.isTuiActivation ? Icons.credit_card_rounded : Icons.qr_code_2_rounded,
                            size: 16,
                            color: widget.accentColor,
                          ),
                          const SizedBox(width: 5),
                          const Text(
                            'Ver / QR',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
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


