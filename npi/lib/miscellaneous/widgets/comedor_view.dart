import 'dart:async';

import 'package:flutter/material.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';

import '../data/service_catalog.dart';
import '../models/comedor_cart_item.dart';
import '../models/comedor_menu.dart';
import '../models/gesture_snapshot.dart';
import '../services/kiosk_qr_server.dart';
import 'cafeteria_category_selector.dart';
import 'comedor_background.dart';
import 'comedor_order_qr_dialog.dart';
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
  static const double _minCardHeight = 104.0;
  int _productsPerPage = 3;

  final KioskQrServer _qrServer = KioskQrServer();
  List<ComedorMenuCategory> _categories = const [];
  final List<ComedorCartItem> _cartItems = [];
  bool _isLoading = true;
  int _selectedCategoryIndex = 0;
  int _productPageIndex = 0;

  final GlobalKey _backButtonKey = GlobalKey();
  final GlobalKey _pillsKey = GlobalKey();
  final GlobalKey _listKey = GlobalKey();
  final GlobalKey _checkoutKey = GlobalKey();
  final GlobalKey _prevPageKey = GlobalKey();
  final GlobalKey _nextPageKey = GlobalKey();
  List<GlobalKey> _pillKeys = const [];

  bool _isBackHighlighted = false;
  int? _highlightedCategoryIndex;
  int? _highlightedProductIndex;
  bool _isPrevPageHighlighted = false;
  bool _isNextPageHighlighted = false;
  bool _isCheckoutHighlighted = false;
  bool _isModalOpen = false;
  StreamSubscription<LeapEvent>? _leapSubscription;

  @override
  void initState() {
    super.initState();
    unawaited(_qrServer.start());
    _loadMenu();
    _leapSubscription = widget.leapEvents.listen(_handleLeapEvent);
  }

  Future<void> _loadMenu() async {
    try {
      final loaded = await ComedorMenuRepository.loadFromAsset();
      if (!mounted) return;
      setState(() {
        _categories = loaded;
        _pillKeys = List.generate(loaded.length, (_) => GlobalKey());
        _selectedCategoryIndex = 0;
        _productPageIndex = 0;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      if (!mounted) return;
      debugPrint('Unable to load Comedor menu: $error');
      debugPrintStack(stackTrace: stackTrace);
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
    unawaited(_qrServer.dispose());
    super.dispose();
  }

  ComedorMenuCategory? get _activeCategory =>
      _categories.isEmpty ? null : _categories[_selectedCategoryIndex];

  int get _cartTotalCount =>
      _cartItems.fold<int>(0, (sum, item) => sum + item.quantity);

  double get _cartTotalPrice =>
      _cartItems.fold<double>(0, (sum, item) => sum + item.subtotal);

  String get _formattedCartTotal =>
      '${_cartTotalPrice.toStringAsFixed(2).replaceAll('.', ',')} €';

  int _quantityInCart(ComedorProduct product) {
    final idx = _cartItems.indexWhere((i) => i.product.name == product.name);
    return idx < 0 ? 0 : _cartItems[idx].quantity;
  }

  void _addProductToCart(ComedorProduct product, int quantityToAdd) {
    if (quantityToAdd <= 0) return;
    setState(() {
      final idx = _cartItems.indexWhere((i) => i.product.name == product.name);
      if (idx < 0) {
        _cartItems.add(
          ComedorCartItem(product: product, quantity: quantityToAdd),
        );
      } else {
        final nextQty = (_cartItems[idx].quantity + quantityToAdd).clamp(1, 9);
        _cartItems[idx] = _cartItems[idx].copyWith(quantity: nextQty);
      }
    });
  }

  void _selectCategoryByTitle(String title) {
    final idx = _categories.indexWhere((c) => c.title == title);
    if (idx < 0) return;
    setState(() {
      _selectedCategoryIndex = idx;
      _productPageIndex = 0;
      _highlightedProductIndex = null;
    });
  }

  int get _productPageCount {
    final productCount = _activeCategory?.products.length ?? 0;
    return productCount == 0 ? 1 : (productCount / _productsPerPage).ceil();
  }

  int get _productPageStart => _productPageIndex * _productsPerPage;

  int get _productPageEnd => (_productPageStart + _productsPerPage).clamp(
    0,
    _activeCategory?.products.length ?? 0,
  );

  void _changeProductPage(int delta) {
    if (_productPageCount <= 1) return;
    setState(() {
      _productPageIndex =
          (_productPageIndex + delta + _productPageCount) % _productPageCount;
      _highlightedProductIndex = null;
    });
  }

  Future<void> _openAddProductDialog(
    ComedorProduct product,
    Color accentColor,
  ) async {
    if (_isModalOpen) return;
    _isModalOpen = true;
    try {
      final addedQuantity = await showDialog<int>(
        context: context,
        builder: (_) => _AddProductToOrderDialog(
          product: product,
          existingQuantity: _quantityInCart(product),
          accentColor: accentColor,
          leapEvents: widget.leapEvents,
        ),
      );
      if (addedQuantity != null && addedQuantity > 0) {
        _addProductToCart(product, addedQuantity);
      }
    } finally {
      _isModalOpen = false;
    }
  }

  Future<void> _openFinalOrderQrDialog(Color accentColor) async {
    if (_isModalOpen || _cartItems.isEmpty) return;
    _isModalOpen = true;
    try {
      await showDialog<void>(
        context: context,
        builder: (_) => ComedorOrderQrDialog(
          items: _cartItems,
          accentColor: accentColor,
          qrServer: _qrServer,
          leapEvents: widget.leapEvents,
          onCartUpdated: (updated) {
            if (!mounted) return;
            setState(() {
              _cartItems
                ..clear()
                ..addAll(updated);
            });
          },
          onOrderCompleted: () {
            if (!mounted) return;
            setState(() => _cartItems.clear());
          },
        ),
      );
    } finally {
      _isModalOpen = false;
    }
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

    final products = _activeCategory?.products ?? const [];

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        if (_isBackHighlighted ||
            _highlightedCategoryIndex != null ||
            _highlightedProductIndex != null ||
            _isCheckoutHighlighted ||
            _isPrevPageHighlighted ||
            _isNextPageHighlighted) {
          setState(() {
            _isBackHighlighted = false;
            _highlightedCategoryIndex = null;
            _highlightedProductIndex = null;
            _isCheckoutHighlighted = false;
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

      final backRect = _globalRectOf(_backButtonKey)?.inflate(10);
      final prevRect = _productPageCount > 1
          ? _globalRectOf(_prevPageKey)?.inflate(8)
          : null;
      final nextRect = _productPageCount > 1
          ? _globalRectOf(_nextPageKey)?.inflate(8)
          : null;
      final listRect = _globalRectOf(_listKey);
      final checkoutRect = _cartItems.isNotEmpty
          ? _globalRectOf(_checkoutKey)?.inflate(8)
          : null;

      bool nextBack = false;
      int? nextCat;
      int? nextProd;
      bool nextCheckout = false;
      bool nextPrev = false;
      bool nextNext = false;

      if (backRect != null && backRect.contains(pointer)) {
        nextBack = true;
      } else {
        for (var i = 0; i < _pillKeys.length; i++) {
          final rect = _globalRectOf(_pillKeys[i])?.inflate(6);
          if (rect != null && rect.contains(pointer)) {
            nextCat = i;
            break;
          }
        }
      }

      if (!nextBack && nextCat == null) {
        if (prevRect != null && prevRect.contains(pointer)) {
          nextPrev = true;
        } else if (nextRect != null && nextRect.contains(pointer)) {
          nextNext = true;
        } else if (listRect != null &&
            listRect.contains(pointer) &&
            _productPageEnd > _productPageStart) {
          final visibleCount = _productPageEnd - _productPageStart;
          final relY = ((pointer.dy - listRect.top) / listRect.height)
              .clamp(0.0, 0.9999);
          nextProd = _productPageStart + (relY * visibleCount).floor();
        } else if (checkoutRect != null && checkoutRect.contains(pointer)) {
          nextCheckout = true;
        }
      }

      if (_isBackHighlighted != nextBack ||
          _highlightedCategoryIndex != nextCat ||
          _highlightedProductIndex != nextProd ||
          _isCheckoutHighlighted != nextCheckout ||
          _isPrevPageHighlighted != nextPrev ||
          _isNextPageHighlighted != nextNext) {
        setState(() {
          _isBackHighlighted = nextBack;
          _highlightedCategoryIndex = nextCat;
          _highlightedProductIndex = nextProd;
          _isCheckoutHighlighted = nextCheckout;
          _isPrevPageHighlighted = nextPrev;
          _isNextPageHighlighted = nextNext;
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    final service = serviceCatalog.firstWhere((o) => o.id == 'cafeteria');

    switch (event.gesture) {
      case LeapGestureType.pinch:
        if (_isBackHighlighted) {
          _confirmExitIfCartNotEmpty(widget.onReturnToHome);
          break;
        }
        final hoveredCat = _highlightedCategoryIndex;
        if (hoveredCat != null) {
          if (hoveredCat != _selectedCategoryIndex) {
            _selectCategoryByTitle(_categories[hoveredCat].title);
          }
        } else if (_isPrevPageHighlighted) {
          _changeProductPage(-1);
        } else if (_isNextPageHighlighted) {
          _changeProductPage(1);
        } else if (_highlightedProductIndex != null && products.isNotEmpty) {
          _openAddProductDialog(
            products[_highlightedProductIndex!.clamp(0, products.length - 1)],
            service.accentColor,
          );
        } else if (_isCheckoutHighlighted && _cartItems.isNotEmpty) {
          _openFinalOrderQrDialog(service.accentColor);
        }
        break;
      case LeapGestureType.tiltLeft:
        _cycleCategory(1);
        break;
      case LeapGestureType.tiltRight:
        _cycleCategory(-1);
        break;
      case LeapGestureType.tiltUp:
        if (widget.onNext != null) {
          _confirmExitIfCartNotEmpty(widget.onNext!);
        }
        break;
      case LeapGestureType.tiltDown:
        if (widget.onPrevious != null) {
          _confirmExitIfCartNotEmpty(widget.onPrevious!);
        }
        break;
      case LeapGestureType.closedFist:
        _confirmExitIfCartNotEmpty(widget.onReturnToHome);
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
    final nextCategory =
        (_selectedCategoryIndex + delta + _categories.length) %
        _categories.length;
    _selectCategoryByTitle(_categories[nextCategory].title);
  }

  void _syncProductsPerPage(int nextPerPage) {
    if (_productsPerPage == nextPerPage) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _productsPerPage == nextPerPage) return;
      setState(() {
        _productsPerPage = nextPerPage;
        _productPageIndex = _productPageIndex.clamp(0, _productPageCount - 1);
        _highlightedProductIndex = null;
      });
    });
  }

  Future<void> _confirmExitIfCartNotEmpty(VoidCallback onConfirmExit) async {
    if (_cartItems.isEmpty) {
      onConfirmExit();
      return;
    }
    if (_isModalOpen) return;
    _isModalOpen = true;

    try {
      final shouldLeave = await showDialog<bool>(
        context: context,
        builder: (_) => _ExitComedorConfirmDialog(
          accentColor: const Color(0xFFFFCA28),
          leapEvents: widget.leapEvents,
        ),
      );
      if (shouldLeave == true && mounted) {
        setState(() => _cartItems.clear());
        onConfirmExit();
      }
    } finally {
      _isModalOpen = false;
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
            final isPortrait = constraints.maxHeight > constraints.maxWidth;
            final horizontalPadding = (constraints.maxWidth * 0.05)
                .clamp(16.0, 24.0)
                .toDouble();
            final iconSize = compact ? 42.0 : 56.0;
            final isKioskWide = constraints.maxWidth >= 900;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                compact ? 6 : 12,
                horizontalPadding,
                compact ? 16 : 28,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: _BackToServicesButton(
                          key: _backButtonKey,
                          isPortrait: isPortrait,
                          isHighlighted: _isBackHighlighted,
                          onPressed: () =>
                              _confirmExitIfCartNotEmpty(widget.onReturnToHome),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const LiveClockBadge(),
                    ],
                  ),
                  SizedBox(height: isPortrait ? 6 : 2),
                  Image.asset(
                    service.imageAsset,
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.contain,
                    semanticLabel: service.title,
                  ),
                  SizedBox(height: compact ? 2 : 5),
                  Header(
                    title: 'Comedor Universitario',
                    subtitle: activeCat?.description ?? service.description,
                    titleFontSize: isPortrait ? (compact ? 29 : 36) : (compact ? 25 : 30),
                    subtitleFontSize: isPortrait ? (compact ? 16.5 : 18) : (compact ? 13.5 : 15),
                  ),
                  SizedBox(height: isPortrait ? 8 : (compact ? 4 : 8)),
                  if (_categories.isNotEmpty)
                    CafeteriaCategorySelector(
                      key: _pillsKey,
                      itemKeys: _pillKeys,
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
                  SizedBox(height: isPortrait ? 10 : (compact ? 6 : 10)),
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
                            : GlassCard(
                                key: _listKey,
                                borderRadius: 30,
                                blurSigma: isKioskWide ? 10 : 0,
                                tintColor: const Color(0xFF08101E),
                                tintAlpha: isKioskWide ? 0.82 : 0.92,
                                padding: EdgeInsets.all(compact ? 12 : 18),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  transitionBuilder: (child, animation) =>
                                      FadeTransition(
                                    opacity: animation,
                                    child: child,
                                  ),
                                  child: Column(
                                    key: ValueKey(
                                      'comedor-$_selectedCategoryIndex-$_productPageIndex-$_productsPerPage',
                                    ),
                                    children: [
                                      Text(
                                        activeCat.title,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: isPortrait ? (compact ? 25 : 30) : (compact ? 21 : 25),
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      SizedBox(height: compact ? 8 : 12),
                                      Expanded(
                                        child: LayoutBuilder(
                                          builder: (context, listConstraints) {
                                            final spacing =
                                                compact ? 8.0 : 12.0;
                                            final adaptivePerPage =
                                                ((listConstraints.maxHeight +
                                                            spacing) /
                                                        (_minCardHeight +
                                                            spacing))
                                                    .floor()
                                                    .clamp(1, 6);

                                            _syncProductsPerPage(
                                              adaptivePerPage,
                                            );

                                            final pageCount =
                                                activeCat.products.isEmpty
                                                    ? 1
                                                    : (activeCat.products.length /
                                                            adaptivePerPage)
                                                        .ceil();
                                            final safePageIndex =
                                                _productPageIndex.clamp(
                                              0,
                                              pageCount - 1,
                                            );
                                            final pageStart =
                                                safePageIndex * adaptivePerPage;
                                            final pageEnd =
                                                (pageStart + adaptivePerPage)
                                                    .clamp(
                                              0,
                                              activeCat.products.length,
                                            );

                                            return Column(
                                              children: [
                                                for (
                                                  var index = pageStart;
                                                  index < pageEnd;
                                                  index++
                                                ) ...[
                                                  Expanded(
                                                    child:
                                                        _HoverableProductCard(
                                                      product: activeCat
                                                          .products[index],
                                                      accentColor:
                                                          service.accentColor,
                                                      quantityInCart:
                                                          _quantityInCart(
                                                        activeCat
                                                            .products[index],
                                                      ),
                                                      isHighlighted:
                                                          _highlightedProductIndex ==
                                                              index,
                                                      onTap: () =>
                                                          _openAddProductDialog(
                                                        activeCat
                                                            .products[index],
                                                        service.accentColor,
                                                      ),
                                                    ),
                                                  ),
                                                  if (index + 1 < pageEnd)
                                                    SizedBox(height: spacing),
                                                ],
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                      if (_productPageCount > 1) ...[
                                        SizedBox(height: compact ? 8 : 12),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            IconButton(
                                              key: _prevPageKey,
                                              onPressed: () =>
                                                  _changeProductPage(-1),
                                              icon: Icon(
                                                Icons.chevron_left_rounded,
                                                color: _isPrevPageHighlighted
                                                    ? service.accentColor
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
                                                '${_productPageIndex + 1} / $_productPageCount',
                                                style: TextStyle(
                                                  color: Colors.white
                                                      .withValues(alpha: 0.9),
                                                  fontSize: compact ? 13 : 15,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              key: _nextPageKey,
                                              onPressed: () =>
                                                  _changeProductPage(1),
                                              icon: Icon(
                                                Icons.chevron_right_rounded,
                                                color: _isNextPageHighlighted
                                                    ? service.accentColor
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
                  if (_cartItems.isNotEmpty) ...[
                    SizedBox(height: compact ? 8 : 10),
                    _BottomOrderCheckoutBar(
                      key: _checkoutKey,
                      itemCount: _cartTotalCount,
                      formattedTotal: _formattedCartTotal,
                      accentColor: service.accentColor,
                      isPortrait: isPortrait,
                      isHighlighted: _isCheckoutHighlighted,
                      onCheckoutPressed: () =>
                          _openFinalOrderQrDialog(service.accentColor),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AddProductToOrderDialog extends StatefulWidget {
  final ComedorProduct product;
  final int existingQuantity;
  final Color accentColor;
  final Stream<LeapEvent> leapEvents;

  const _AddProductToOrderDialog({
    required this.product,
    required this.existingQuantity,
    required this.accentColor,
    required this.leapEvents,
  });

  @override
  State<_AddProductToOrderDialog> createState() =>
      _AddProductToOrderDialogState();
}

class _AddProductToOrderDialogState extends State<_AddProductToOrderDialog> {
  int _quantity = 1;
  StreamSubscription<LeapEvent>? _leapSub;

  @override
  void initState() {
    super.initState();
    _leapSub = widget.leapEvents.listen(_handleLeapEvent);
  }

  @override
  void dispose() {
    _leapSub?.cancel();
    super.dispose();
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.closedFist:
        Navigator.of(context).pop();
        break;
      case LeapGestureType.pinch:
      case LeapGestureType.swipeUp:
      case LeapGestureType.swipeDown:
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeRight:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
      case LeapGestureType.tiltLeft:
      case LeapGestureType.tiltRight:
      case LeapGestureType.openHand:
        break;
    }
  }

  String get _formattedLineTotal {
    final total = widget.product.price * _quantity;
    return '${total.toStringAsFixed(2).replaceAll('.', ',')} €';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isPortrait = size.height > size.width;

    return Dialog(
      backgroundColor: const Color(0xFF0A1222),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isPortrait ? 10 : 24,
        vertical: isPortrait ? 20 : 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(color: widget.accentColor, width: 2.2),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 660,
          maxHeight: size.height * 0.90,
        ),
        child: Padding(
          padding: EdgeInsets.all(isPortrait ? 24 : 26),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        widget.product.imageAsset,
                        width: isPortrait ? 92 : 84,
                        height: isPortrait ? 92 : 84,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isPortrait ? 24 : 21,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${widget.product.formattedPrice} · ${widget.product.calories}',
                            style: TextStyle(
                              color: const Color(0xFFFFE082),
                              fontSize: isPortrait ? 17.5 : 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (widget.existingQuantity > 0) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Ya tienes ${widget.existingQuantity} en tu pedido',
                              style: TextStyle(
                                color: const Color(0xFF86EFAC),
                                fontSize: isPortrait ? 18 : 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  widget.product.description,
                  style: TextStyle(
                    color: const Color(0xFFF1F5F9),
                    fontSize: isPortrait ? 17 : 15.5,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: widget.product.allergens.isEmpty
                      ? const [
                          _AllergenBadge(
                            icon: Icons.check_circle_outline_rounded,
                            label: 'Sin alérgenos declarados',
                            bg: Color(0xFF06291A),
                            border: Color(0xFF00E676),
                            fg: Color(0xFFB9F6CA),
                          ),
                        ]
                      : widget.product.allergens
                            .map(
                              (a) => _AllergenBadge(
                                icon: Icons.warning_amber_rounded,
                                label: 'Alérgeno: $a',
                                bg: const Color(0xFF2B1D04),
                                border: const Color(0xFFFFCA28),
                                fg: const Color(0xFFFFECB3),
                              ),
                            )
                            .toList(growable: false),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isPortrait ? 18 : 16,
                    vertical: isPortrait ? 18 : 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111C33),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Cantidad',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isPortrait ? 22 : 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Row(
                        children: [
                          _DialogStepButton(
                            icon: Icons.remove_rounded,
                            enabled: _quantity > 1,
                            isPortrait: isPortrait,
                            onPressed: () => setState(() {
                              if (_quantity > 1) _quantity--;
                            }),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isPortrait ? 20 : 18,
                            ),
                            child: Text(
                              '$_quantity',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isPortrait ? 32 : 26,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          _DialogStepButton(
                            icon: Icons.add_rounded,
                            enabled: _quantity < 9,
                            isPortrait: isPortrait,
                            onPressed: () => setState(() {
                              if (_quantity < 9) _quantity++;
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _SubtleCancelButton(
                        label: 'Cancelar',
                        isPortrait: isPortrait,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: _SubtleConfirmButton(
                        label: 'Añadir · $_formattedLineTotal',
                        accentColor: widget.accentColor,
                        isPortrait: isPortrait,
                        onPressed: () => Navigator.of(context).pop(_quantity),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BottomOrderCheckoutBar extends StatefulWidget {
  final int itemCount;
  final String formattedTotal;
  final Color accentColor;
  final bool isPortrait;
  final bool isHighlighted;
  final VoidCallback onCheckoutPressed;

  const _BottomOrderCheckoutBar({
    super.key,
    required this.itemCount,
    required this.formattedTotal,
    required this.accentColor,
    required this.isPortrait,
    this.isHighlighted = false,
    required this.onCheckoutPressed,
  });

  @override
  State<_BottomOrderCheckoutBar> createState() =>
      _BottomOrderCheckoutBarState();
}

class _BottomOrderCheckoutBarState extends State<_BottomOrderCheckoutBar> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _isHovered || widget.isHighlighted;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 500;
        final isKioskPortrait = widget.isPortrait && !isNarrow;

        final bagBadge = Container(
          padding: EdgeInsets.symmetric(
            horizontal: isNarrow ? 12 : (isKioskPortrait ? 18 : 16),
            vertical: isNarrow ? 10 : (isKioskPortrait ? 15 : 13),
          ),
          decoration: BoxDecoration(
            color: const Color(0xFF16233B),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.24),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.shopping_bag_rounded,
                size: isNarrow ? 24 : (isKioskPortrait ? 32 : 28),
                color: widget.accentColor,
              ),
              const SizedBox(width: 8),
              Text(
                '${widget.itemCount}',
                style: textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontSize: isNarrow ? 19 : (isKioskPortrait ? 25 : 22),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        );

        final totalInfo = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tu pedido',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
                color: const Color(0xFFCBD5E1),
                fontSize: isNarrow ? 13.5 : (isKioskPortrait ? 17.5 : 16),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.formattedTotal,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontSize: isNarrow ? 22 : (isKioskPortrait ? 30 : 26),
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        );

        final checkoutButton = AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          decoration: BoxDecoration(
            color: active
                ? Color.alphaBlend(
                    Colors.white.withValues(alpha: 0.14),
                    widget.accentColor,
                  )
                : widget.accentColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: active ? Colors.white : Colors.transparent,
              width: 2.0,
            ),
          ),
          child: TextButton.icon(
            onPressed: widget.onCheckoutPressed,
            icon: Icon(
              Icons.qr_code_2_rounded,
              size: isNarrow ? 24 : (isKioskPortrait ? 32 : 28),
              color: const Color(0xFF08101E),
            ),
            label: Text(
              'Finalizar pedido',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium?.copyWith(
                color: const Color(0xFF08101E),
                fontSize: isNarrow ? 17.5 : (isKioskPortrait ? 22 : 20),
                fontWeight: FontWeight.w900,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(
                horizontal: isNarrow ? 18 : (isKioskPortrait ? 28 : 26),
                vertical: isNarrow ? 16 : (isKioskPortrait ? 22 : 19),
              ),
            ),
          ),
        );

        return MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onCheckoutPressed,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              padding: EdgeInsets.symmetric(
                horizontal: isNarrow ? 16 : (isKioskPortrait ? 24 : 22),
                vertical: isNarrow ? 14 : (isKioskPortrait ? 20 : 18),
              ),
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xF5101D36)
                    : const Color(0xEC0A1222),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: active
                      ? widget.accentColor
                      : widget.accentColor.withValues(alpha: 0.85),
                  width: active ? 2.8 : 2.0,
                ),
              ),
              child: isNarrow
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            bagBadge,
                            const SizedBox(width: 14),
                            Expanded(child: totalInfo),
                          ],
                        ),
                        const SizedBox(height: 12),
                        checkoutButton,
                      ],
                    )
                  : Row(
                      children: [
                        bagBadge,
                        const SizedBox(width: 18),
                        Expanded(child: totalInfo),
                        const SizedBox(width: 14),
                        checkoutButton,
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

class _HoverableProductCard extends StatefulWidget {
  final ComedorProduct product;
  final Color accentColor;
  final int quantityInCart;
  final bool isHighlighted;
  final VoidCallback onTap;

  const _HoverableProductCard({
    required this.product,
    required this.accentColor,
    required this.quantityInCart,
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
    final radius = BorderRadius.circular(22);
    final size = MediaQuery.sizeOf(context);
    final isPortrait = size.height > size.width;
    final isCompact = size.width < 520;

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
                : widget.quantityInCart > 0
                ? const Color(0xFF00E676).withValues(alpha: 0.70)
                : Colors.white.withValues(alpha: 0.20),
            width: isSelected ? 1.8 : 1.2,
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
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 11 : 13,
                vertical: isCompact ? 9 : 11,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      widget.product.imageAsset,
                      width: isCompact ? 54 : 62,
                      height: isCompact ? 54 : 62,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: isCompact ? 10 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isPortrait ? 20.5 : (isCompact ? 17 : 18.5),
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: isCompact ? 3 : 4),
                        Text(
                          widget.product.description,
                          maxLines: isCompact ? 2 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFE2E8F0),
                            fontSize: isPortrait ? 15.5 : (isCompact ? 13.5 : 14.5),
                            height: 1.22,
                          ),
                        ),
                        SizedBox(height: isCompact ? 4 : 5),
                        Text(
                          widget.product.allergens.isEmpty
                              ? '${widget.product.calories} · Sin alérgenos'
                              : '${widget.product.calories} · Alérgenos: ${widget.product.allergens.join(', ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFFFE082),
                            fontSize: isPortrait ? 14.5 : (isCompact ? 12.5 : 13.5),
                            fontWeight: FontWeight.w700,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: isCompact ? 8 : 10),
                  if (isCompact)
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        if (widget.quantityInCart > 0) ...[
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isPortrait ? 11 : 9,
                              vertical: isPortrait ? 5 : 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF06291A),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF00E676),
                                width: 1.3,
                              ),
                            ),
                            child: Text(
                              '${widget.quantityInCart} en pedido',
                              style: const TextStyle(
                                color: Color(0xFFB9F6CA),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: widget.accentColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            widget.product.formattedPrice,
                            style: const TextStyle(
                              color: Color(0xFF08101E),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.quantityInCart > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF06291A),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(
                                color: const Color(0xFF00E676),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              '${widget.quantityInCart} en pedido',
                              style: const TextStyle(
                                color: Color(0xFFB9F6CA),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: widget.accentColor,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            widget.product.formattedPrice,
                            style: const TextStyle(
                              color: Color(0xFF08101E),
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ],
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

class _AllergenBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color border;
  final Color fg;

  const _AllergenBadge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: border),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DialogStepButton extends StatefulWidget {
  final IconData icon;
  final bool enabled;
  final bool isPortrait;
  final VoidCallback onPressed;

  const _DialogStepButton({
    required this.icon,
    required this.enabled,
    required this.isPortrait,
    required this.onPressed,
  });

  @override
  State<_DialogStepButton> createState() => _DialogStepButtonState();
}

class _DialogStepButtonState extends State<_DialogStepButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final dim = widget.isPortrait ? 76.0 : 62.0;

    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: dim,
          height: dim,
          decoration: BoxDecoration(
            color: !widget.enabled
                ? const Color(0xFF0B1426).withValues(alpha: 0.5)
                : _isHovered
                ? const Color(0xFF243963)
                : const Color(0xFF13203B),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: !widget.enabled
                  ? Colors.white.withValues(alpha: 0.14)
                  : _isHovered
                  ? Colors.white.withValues(alpha: 0.78)
                  : Colors.white.withValues(alpha: 0.42),
              width: 1.8,
            ),
          ),
          child: Icon(
            widget.icon,
            color: widget.enabled
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
            size: widget.isPortrait ? 38 : 30,
          ),
        ),
      ),
    );
  }
}

class _SubtleCancelButton extends StatefulWidget {
  final String label;
  final bool isPortrait;
  final VoidCallback onPressed;

  const _SubtleCancelButton({
    required this.label,
    required this.isPortrait,
    required this.onPressed,
  });

  @override
  State<_SubtleCancelButton> createState() => _SubtleCancelButtonState();
}

class _SubtleCancelButtonState extends State<_SubtleCancelButton> {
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
          color: _isHovered ? const Color(0xFF1F3154) : const Color(0xFF14223D),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered
                ? Colors.white.withValues(alpha: 0.78)
                : Colors.white.withValues(alpha: 0.40),
            width: 1.8,
          ),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              vertical: widget.isPortrait ? 24 : 18,
              horizontal: 14,
            ),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: widget.isPortrait ? 20.5 : 17.5,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubtleConfirmButton extends StatefulWidget {
  final String label;
  final Color accentColor;
  final bool isPortrait;
  final VoidCallback onPressed;

  const _SubtleConfirmButton({
    required this.label,
    required this.accentColor,
    required this.isPortrait,
    required this.onPressed,
  });

  @override
  State<_SubtleConfirmButton> createState() => _SubtleConfirmButtonState();
}

class _SubtleConfirmButtonState extends State<_SubtleConfirmButton> {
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
          borderRadius: BorderRadius.circular(20),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(
              vertical: widget.isPortrait ? 24 : 18,
              horizontal: 18,
            ),
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: const Color(0xFF08101E),
              fontWeight: FontWeight.w900,
              fontSize: widget.isPortrait ? 21 : 18,
            ),
          ),
        ),
      ),
    );
  }
}

class _BackToServicesButton extends StatefulWidget {
  final bool isPortrait;
  final bool isHighlighted;
  final VoidCallback onPressed;

  const _BackToServicesButton({
    super.key,
    required this.isPortrait,
    this.isHighlighted = false,
    required this.onPressed,
  });

  @override
  State<_BackToServicesButton> createState() => _BackToServicesButtonState();
}

class _BackToServicesButtonState extends State<_BackToServicesButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _isHovered || widget.isHighlighted;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: active ? const Color(0xEE1D2E4F) : const Color(0xCC0D192E),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: active
              ? Colors.white.withValues(alpha: 0.85)
              : Colors.white.withValues(alpha: 0.45),
             width: 1.8,
          ),
        ),
        child: TextButton.icon(
          onPressed: widget.onPressed,
          icon: Icon(
            Icons.arrow_back,
            size: widget.isPortrait ? 28 : 23,
          ),
          label: Text(
            'Volver a servicios',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: widget.isPortrait ? 26 : 23,
            ),
          ),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: widget.isPortrait ? 24 : 18,
              vertical: widget.isPortrait ? 18 : 13,
            ),
          ),
        ),
      ),
    );
  }
}
enum _ExitDialogAction { stay, leave }

class _ExitComedorConfirmDialog extends StatefulWidget {
  final Color accentColor;
  final Stream<LeapEvent> leapEvents;

  const _ExitComedorConfirmDialog({
    required this.accentColor,
    required this.leapEvents,
  });

  @override
  State<_ExitComedorConfirmDialog> createState() =>
      _ExitComedorConfirmDialogState();
}

class _ExitComedorConfirmDialogState extends State<_ExitComedorConfirmDialog> {
  final GlobalKey _stayButtonKey = GlobalKey();
  final GlobalKey _leaveButtonKey = GlobalKey();
  _ExitDialogAction? _leapHoveredAction;
  StreamSubscription<LeapEvent>? _leapSub;
  bool _didClose = false;

  @override
  void initState() {
    super.initState();
    _leapSub = widget.leapEvents.listen(_handleLeapEvent);
  }

  @override
  void dispose() {
    _leapSub?.cancel();
    super.dispose();
  }

  void _closeWith(bool shouldLeave) {
    if (_didClose || !mounted) return;
    _didClose = true;
    Navigator.of(context).pop(shouldLeave);
  }

  Rect? _globalRectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || _didClose) return;

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        if (_leapHoveredAction != null) {
          setState(() => _leapHoveredAction = null);
        }
        return;
      }

      final size = MediaQuery.sizeOf(context);
      final pointer = Offset(
        event.normalizedX.clamp(0.0, 1.0) * size.width,
        event.normalizedY.clamp(0.0, 1.0) * size.height,
      );

      final stayRect = _globalRectOf(_stayButtonKey)?.inflate(10);
      final leaveRect = _globalRectOf(_leaveButtonKey)?.inflate(10);

      _ExitDialogAction? nextAction;
      if (stayRect != null && stayRect.contains(pointer)) {
        nextAction = _ExitDialogAction.stay;
      } else if (leaveRect != null && leaveRect.contains(pointer)) {
        nextAction = _ExitDialogAction.leave;
      }

      if (_leapHoveredAction != nextAction) {
        setState(() => _leapHoveredAction = nextAction);
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.pinch:
        if (_leapHoveredAction == _ExitDialogAction.stay) {
          _closeWith(false);
        } else if (_leapHoveredAction == _ExitDialogAction.leave) {
          _closeWith(true);
        }
        break;
      case LeapGestureType.closedFist:
        _closeWith(false);
        break;
      case LeapGestureType.swipeUp:
      case LeapGestureType.swipeDown:
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeRight:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
      case LeapGestureType.tiltLeft:
      case LeapGestureType.tiltRight:
      case LeapGestureType.openHand:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isCompactWidth = size.width < 520;
    final isKioskPortrait = size.height > size.width && !isCompactWidth;
    final textTheme = Theme.of(context).textTheme;

    final stayButton = _ExitDialogActionButton(
      key: _stayButtonKey,
      label: 'Seguir pidiendo',
      isPrimary: false,
      accentColor: widget.accentColor,
      isCompactWidth: isCompactWidth,
      isKioskPortrait: isKioskPortrait,
      isHighlighted: _leapHoveredAction == _ExitDialogAction.stay,
      onPressed: () => _closeWith(false),
    );

    final leaveButton = _ExitDialogActionButton(
      key: _leaveButtonKey,
      label: 'Salir y vaciar',
      isPrimary: true,
      accentColor: widget.accentColor,
      isCompactWidth: isCompactWidth,
      isKioskPortrait: isKioskPortrait,
      isHighlighted: _leapHoveredAction == _ExitDialogAction.leave,
      onPressed: () => _closeWith(true),
    );

    return Dialog(
      backgroundColor: const Color(0xFF0A1222),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isCompactWidth ? 16 : 28,
        vertical: 24,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(30),
        side: BorderSide(color: widget.accentColor, width: 2.2),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 700,
          maxHeight: size.height * 0.90,
        ),
        child: Padding(
          padding: EdgeInsets.all(
            isCompactWidth ? 22 : (isKioskPortrait ? 28 : 30),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: widget.accentColor,
                      size: isCompactWidth ? 32 : (isKioskPortrait ? 40 : 38),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '¿Salir del Comedor?',
                        style: textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontSize: isCompactWidth
                              ? 22
                              : (isKioskPortrait ? 30 : 28),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tienes productos en tu pedido. Si cambias de sección ahora, se perderá todo el carrito.',
                  style: textTheme.bodyLarge?.copyWith(
                    color: const Color(0xFFE2E8F0),
                    fontSize: isCompactWidth
                        ? 16.5
                        : (isKioskPortrait ? 21 : 19.5),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 26),
                if (isCompactWidth)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      leaveButton,
                      const SizedBox(height: 12),
                      stayButton,
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(child: stayButton),
                      const SizedBox(width: 16),
                      Expanded(child: leaveButton),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExitDialogActionButton extends StatefulWidget {
  final String label;
  final bool isPrimary;
  final Color accentColor;
  final bool isCompactWidth;
  final bool isKioskPortrait;
  final bool isHighlighted;
  final VoidCallback onPressed;

  const _ExitDialogActionButton({
    super.key,
    required this.label,
    required this.isPrimary,
    required this.accentColor,
    required this.isCompactWidth,
    required this.isKioskPortrait,
    required this.isHighlighted,
    required this.onPressed,
  });

  @override
  State<_ExitDialogActionButton> createState() =>
      _ExitDialogActionButtonState();
}

class _ExitDialogActionButtonState extends State<_ExitDialogActionButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _isHovered || widget.isHighlighted;
    final radius = BorderRadius.circular(20);

    final bgColor = widget.isPrimary
        ? (active
              ? Color.alphaBlend(
                  Colors.white.withValues(alpha: 0.14),
                  widget.accentColor,
                )
              : widget.accentColor)
        : (active ? const Color(0xFF1F3154) : const Color(0xFF14223D));

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: radius,
          border: Border.all(
            color: widget.isPrimary
                ? (active ? Colors.white : widget.accentColor)
                : (active
                      ? widget.accentColor
                      : Colors.white.withValues(alpha: 0.42)),
            width: active ? 2.4 : 1.8,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onPressed,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.isCompactWidth ? 16 : 20,
                vertical: widget.isCompactWidth
                    ? 16
                    : (widget.isKioskPortrait ? 22 : 19),
              ),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: widget.isPrimary
                      ? const Color(0xFF08101E)
                      : Colors.white,
                  fontSize: widget.isCompactWidth
                      ? 17.5
                      : (widget.isKioskPortrait ? 21 : 19.5),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}