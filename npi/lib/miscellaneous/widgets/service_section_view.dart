import 'dart:async';

import 'package:flutter/material.dart';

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

  const ServiceSectionView({
    super.key,
    required this.service,
    this.categories = const [],
    required this.gestureSnapshot,
    this.leapEvents,
    this.isActive = true,
    this.onPrevious,
    this.onNext,
    required this.onReturnToHome,
    required this.onMockReturnGesture,
  });

  @override
  State<ServiceSectionView> createState() => _ServiceSectionViewState();
}

class _ServiceSectionViewState extends State<ServiceSectionView> {
  static const double _minItemHeight = 104.0;
  int _itemsPerPage = 3;

  void _syncItemsPerPage(int nextPerPage) {
    if (_itemsPerPage == nextPerPage) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _itemsPerPage == nextPerPage) return;
      setState(() {
        _itemsPerPage = nextPerPage;
        _itemPageIndex = _itemPageIndex.clamp(0, _itemPageCount - 1);
        _highlightedItemIndex = null;
      });
    });
  }

  late List<ServiceSectionCategory> _categories;
  int _selectedCategoryIndex = 0;
  int _itemPageIndex = 0;
  int? _highlightedCategoryIndex;
  int? _highlightedItemIndex;
  final GlobalKey _pillsKey = GlobalKey();
  final GlobalKey _listKey = GlobalKey();
  final GlobalKey _prevPageKey = GlobalKey();
  final GlobalKey _nextPageKey = GlobalKey();
  bool _isPrevPageHighlighted = false;
  bool _isNextPageHighlighted = false;
  bool _isLoadingCategories = true;
  String? _categoryLoadError;
  bool _isModalOpen = false;
  StreamSubscription<LeapEvent>? _leapSubscription;

  @override
  void initState() {
    super.initState();
    _categories = widget.categories;
    _isLoadingCategories = _categories.isEmpty;
    _loadCategoriesFromJson();
    _subscribeToLeapEvents();
  }

  Future<void> _loadCategoriesFromJson() async {
    try {
      final loaded = await ServiceSectionRepository.loadFromAsset();
      final sectionCategories =
          findCategoriesForService(loaded, widget.service.id);
      if (!mounted) return;
      if (sectionCategories == null || sectionCategories.isEmpty) {
        setState(() {
          _isLoadingCategories = false;
          _categoryLoadError =
              'No hay categorías disponibles para este servicio.';
        });
        return;
      }
      setState(() {
        _categories = sectionCategories;
        _selectedCategoryIndex = 0;
        _itemPageIndex = 0;
        _isLoadingCategories = false;
        _categoryLoadError = null;
      });
    } catch (error, stackTrace) {
      debugPrint('Unable to load service section data: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isLoadingCategories = false;
        if (_categories.isEmpty) {
          _categoryLoadError =
              'No se pudo cargar la información de este servicio.';
        }
      });
    }
  }

  @override
  void didUpdateWidget(covariant ServiceSectionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.service.id != widget.service.id) {
      _categories = widget.categories;
      _selectedCategoryIndex = 0;
      _itemPageIndex = 0;
      _isLoadingCategories = _categories.isEmpty;
      _categoryLoadError = null;
      _highlightedCategoryIndex = null;
      _highlightedItemIndex = null;
      _loadCategoriesFromJson();
    } else if (oldWidget.categories != widget.categories) {
      _categories = widget.categories;
      _selectedCategoryIndex =
          _selectedCategoryIndex.clamp(0, _categories.length - 1);
      _itemPageIndex = 0;
      _highlightedCategoryIndex = null;
      _highlightedItemIndex = null;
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

  ServiceSectionCategory? get _activeCategory => _categories.isEmpty
      ? null
      : _categories[_selectedCategoryIndex.clamp(0, _categories.length - 1)];

  int get _itemPageCount {
    final itemCount = _activeCategory?.items.length ?? 0;
    return itemCount == 0 ? 1 : (itemCount / _itemsPerPage).ceil();
  }

  int get _itemPageStart => _itemPageIndex * _itemsPerPage;

  int get _itemPageEnd => (_itemPageStart + _itemsPerPage)
      .clamp(0, _activeCategory?.items.length ?? 0);

  Future<void> _openItemModal(ServiceSectionItem item) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => ServiceItemQrDialog(
          serviceTitle: widget.service.title,
          categoryTitle: _activeCategory?.title ?? widget.service.title,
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
    final items = activeCat?.items ?? const <ServiceSectionItem>[];

    return ComedorBackground(
      theme: sectionThemeFromServiceId(widget.service.id),
      glowColor: widget.service.accentColor,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 680;
            final horizontalPadding = (constraints.maxWidth * 0.055)
                .clamp(16.0, 24.0)
                .toDouble();
            final iconSize = compact ? 44.0 : 58.0;
            final isKioskWide = constraints.maxWidth >= 900;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                compact ? 4 : 12,
                horizontalPadding,
                compact ? 16 : 28,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: _SectionBackButton(
                          onPressed: widget.onReturnToHome,
                        ),
                      ),
                      const SizedBox(width: 8),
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
                    subtitle: activeCat?.description ?? widget.service.description,
                    titleFontSize: compact ? 23 : 29,
                    subtitleFontSize: compact ? 12 : 13.5,
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  if (activeCat != null)
                    CafeteriaCategorySelector(
                      key: _pillsKey,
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
                    child: _isLoadingCategories
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFFFFC45C),
                            ),
                          )
                        : activeCat == null
                            ? Center(
                                child: Text(
                                  _categoryLoadError ??
                                      'No hay información disponible para este servicio.',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              )
                            : items.isEmpty
                                ? CafeteriaCategoryView(
                                    category: activeCat,
                                    accentColor: widget.service.accentColor,
                                    compact: compact,
                                  )
                                : GlassCard(
                                    key: _listKey,
                                    borderRadius: 30,
                                    blurSigma: isKioskWide ? 10 : 0,
                                    tintColor: const Color(0xFF08101E),
                                    tintAlpha: isKioskWide ? 0.82 : 0.92,
                                    padding: EdgeInsets.all(compact ? 12 : 18),
                                    child: AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      transitionBuilder: (child, animation) =>
                                          FadeTransition(
                                        opacity: animation,
                                        child: child,
                                      ),
                                      child: Column(
                                        key: ValueKey(
                                          'section-$_selectedCategoryIndex-$_itemPageIndex-$_itemsPerPage',
                                        ),
                                        children: [
                                          Text(
                                            activeCat.title,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: compact ? 19 : 23,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          SizedBox(height: compact ? 8 : 12),
                                          Expanded(
                                            child: LayoutBuilder(
                                              builder:
                                                  (context, listConstraints) {
                                                final spacing =
                                                    compact ? 8.0 : 12.0;
                                                final adaptivePerPage =
                                                    ((listConstraints.maxHeight +
                                                                spacing) /
                                                            (_minItemHeight +
                                                                spacing))
                                                        .floor()
                                                        .clamp(1, 6);

                                                _syncItemsPerPage(
                                                  adaptivePerPage,
                                                );

                                                final pageCount = items.isEmpty
                                                    ? 1
                                                    : (items.length /
                                                            adaptivePerPage)
                                                        .ceil();
                                                final safePageIndex =
                                                    _itemPageIndex.clamp(
                                                  0,
                                                  pageCount - 1,
                                                );
                                                final pageStart =
                                                    safePageIndex *
                                                        adaptivePerPage;
                                                final pageEnd =
                                                    (pageStart +
                                                            adaptivePerPage)
                                                        .clamp(0, items.length);

                                                return Column(
                                                  children: [
                                                    for (
                                                      var index = pageStart;
                                                      index < pageEnd;
                                                      index++
                                                    ) ...[
                                                      Expanded(
                                                        child:
                                                            _HoverableSectionItemCard(
                                                          item: items[index],
                                                          accentColor: widget
                                                              .service
                                                              .accentColor,
                                                          isHighlighted:
                                                              _highlightedItemIndex ==
                                                                  index,
                                                          onTap: () =>
                                                              _openItemModal(
                                                            items[index],
                                                          ),
                                                        ),
                                                      ),
                                                      if (index + 1 < pageEnd)
                                                        SizedBox(
                                                          height: spacing,
                                                        ),
                                                    ],
                                                  ],
                                                );
                                              },
                                            ),
                                          ),
                                          if (_itemPageCount > 1) ...[
                                            SizedBox(height: compact ? 8 : 12),
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                IconButton(
                                                  key: _prevPageKey,
                                                  onPressed: () =>
                                                      _changeItemPage(-1),
                                                  icon: Icon(
                                                    Icons.chevron_left_rounded,
                                                    color: _isPrevPageHighlighted
                                                        ? widget.service.accentColor
                                                        : Colors.white,
                                                  ),
                                                  tooltip: 'Página anterior',
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                      ),
                                                  child: Text(
                                                    '${_itemPageIndex + 1} / $_itemPageCount',
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                        alpha: 0.9,
                                                      ),
                                                      fontSize:
                                                          compact ? 13 : 15,
                                                      fontWeight:
                                                          FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  key: _nextPageKey,
                                                  onPressed: () =>
                                                      _changeItemPage(1),
                                                  icon: Icon(
                                                    Icons.chevron_right_rounded,
                                                    color: _isNextPageHighlighted
                                                        ? widget.service.accentColor
                                                        : Colors.white,
                                                  ),
                                                  tooltip: 'Página siguiente',
                                                ),
                                              ],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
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
      _selectedCategoryIndex = selectedIndex;
      _itemPageIndex = 0;
      _highlightedItemIndex = null;
    });
  }

  void _changeItemPage(int delta) {
    if (_itemPageCount <= 1) return;
    setState(() {
      _itemPageIndex =
          (_itemPageIndex + delta + _itemPageCount) % _itemPageCount;
      _highlightedItemIndex = null;
    });
  }

  Rect? _globalRectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    final topLeft = box.localToGlobal(Offset.zero);
    return topLeft & box.size;
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || !widget.isActive || _categories.isEmpty || _isModalOpen) {
      return;
    }

    final items = _activeCategory?.items ?? const <ServiceSectionItem>[];

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        if (_highlightedCategoryIndex != null ||
            _highlightedItemIndex != null ||
            _isPrevPageHighlighted ||
            _isNextPageHighlighted) {
          setState(() {
            _highlightedCategoryIndex = null;
            _highlightedItemIndex = null;
            _isPrevPageHighlighted = false;
            _isNextPageHighlighted = false;
          });
        }
        return;
      }

      final screenSize = MediaQuery.of(context).size;
      final pointer = Offset(
        event.normalizedX.clamp(0.0, 1.0) * screenSize.width,
        event.normalizedY.clamp(0.0, 1.0) * screenSize.height,
      );

      final pillsRect = _globalRectOf(_pillsKey);
      final prevRect =
          _itemPageCount > 1 ? _globalRectOf(_prevPageKey)?.inflate(8) : null;
      final nextRect =
          _itemPageCount > 1 ? _globalRectOf(_nextPageKey)?.inflate(8) : null;
      final listRect = _globalRectOf(_listKey);

      int? nextCat;
      int? nextItem;
      bool nextPrev = false;
      bool nextNext = false;

      if (pillsRect != null &&
          pillsRect.inflate(8).contains(pointer) &&
          _categories.isNotEmpty) {
        final relX = ((pointer.dx - pillsRect.left) / pillsRect.width)
            .clamp(0.0, 0.9999);
        nextCat = (relX * _categories.length).floor();
      } else if (prevRect != null && prevRect.contains(pointer)) {
        nextPrev = true;
      } else if (nextRect != null && nextRect.contains(pointer)) {
        nextNext = true;
      } else if (listRect != null &&
          listRect.contains(pointer) &&
          _itemPageEnd > _itemPageStart) {
        final visibleCount = _itemPageEnd - _itemPageStart;
        final relY = ((pointer.dy - listRect.top) / listRect.height)
            .clamp(0.0, 0.9999);
        nextItem = _itemPageStart + (relY * visibleCount).floor();
      }

      if (_highlightedCategoryIndex != nextCat ||
          _highlightedItemIndex != nextItem ||
          _isPrevPageHighlighted != nextPrev ||
          _isNextPageHighlighted != nextNext) {
        setState(() {
          _highlightedCategoryIndex = nextCat;
          _highlightedItemIndex = nextItem;
          _isPrevPageHighlighted = nextPrev;
          _isNextPageHighlighted = nextNext;
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.pinch:
        final hoveredCat = _highlightedCategoryIndex;
        if (hoveredCat != null && hoveredCat != _selectedCategoryIndex) {
          _selectCategory(_categories[hoveredCat].title);
        } else if (_isPrevPageHighlighted) {
          _changeItemPage(-1);
        } else if (_isNextPageHighlighted) {
          _changeItemPage(1);
        } else if (_highlightedItemIndex != null && items.isNotEmpty) {
          _openItemModal(
            items[_highlightedItemIndex!.clamp(0, items.length - 1)],
          );
        }
        break;
      case LeapGestureType.tiltLeft:
        _cycleCategory(1);
        break;
      case LeapGestureType.tiltRight:
        _cycleCategory(-1);
        break;
      case LeapGestureType.tiltUp:
        widget.onNext?.call();
        break;
      case LeapGestureType.tiltDown:
        widget.onPrevious?.call();
        break;
      case LeapGestureType.closedFist:
        widget.onReturnToHome();
        break;
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeRight:
      case LeapGestureType.swipeUp:
      case LeapGestureType.swipeDown:
      case LeapGestureType.openHand:
        break;
    }
  }

  void _cycleCategory(int delta) {
    final nextIndex =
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
        child: Material(
          color: const Color(0xB308101E),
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
                      mainAxisSize: MainAxisSize.min,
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
                          widget.item.isTuiActivation
                              ? Icons.credit_card_rounded
                              : widget.item.busStops.isNotEmpty
                                  ? Icons.map_rounded
                                  : Icons.qr_code_2_rounded,
                          size: 16,
                          color: widget.accentColor,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          widget.item.isTuiActivation
                              ? 'Validar TUI'
                              : widget.item.busStops.isNotEmpty
                                  ? 'Ver mapa'
                                  : 'Ver / QR',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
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
    );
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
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