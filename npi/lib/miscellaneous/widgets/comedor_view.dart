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
  static const double _minCardHeight = 96.0;
  int _productsPerPage = 3;

  final KioskQrServer _qrServer = KioskQrServer();
  List<ComedorMenuCategory> _categories = const [];
  final List<ComedorCartItem> _cartItems = [];
  bool _isLoading = true;
  int _selectedCategoryIndex = 0;
  int _productPageIndex = 0;
  final GlobalKey _pillsKey = GlobalKey();
  final GlobalKey _listKey = GlobalKey();
  int? _highlightedCategoryIndex;
  int? _highlightedProductIndex;
  final GlobalKey _checkoutKey = GlobalKey();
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
        if (_highlightedCategoryIndex != null ||
            _highlightedProductIndex != null ||
            _isCheckoutHighlighted) {
          setState(() {
            _highlightedCategoryIndex = null;
            _highlightedProductIndex = null;
            _isCheckoutHighlighted = false;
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
      final listRect = _globalRectOf(_listKey);
      final checkoutRect =
          _cartItems.isNotEmpty ? _globalRectOf(_checkoutKey) : null;

      int? nextCat;
      int? nextProd;
      bool nextCheckout = false;

      if (pillsRect != null &&
          pillsRect.inflate(8).contains(pointer) &&
          _categories.isNotEmpty) {
        final relX = ((pointer.dx - pillsRect.left) / pillsRect.width)
            .clamp(0.0, 0.9999);
        nextCat = (relX * _categories.length).floor();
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

      if (_highlightedCategoryIndex != nextCat ||
          _highlightedProductIndex != nextProd ||
          _isCheckoutHighlighted != nextCheckout) {
        setState(() {
          _highlightedCategoryIndex = nextCat;
          _highlightedProductIndex = nextProd;
          _isCheckoutHighlighted = nextCheckout;
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    final service = serviceCatalog.firstWhere((o) => o.id == 'cafeteria');

    switch (event.gesture) {
      case LeapGestureType.pinch:
        final hoveredCat = _highlightedCategoryIndex;
        if (hoveredCat != null) {
          if (hoveredCat != _selectedCategoryIndex) {
            _selectCategoryByTitle(_categories[hoveredCat].title);
          }
        } else if (_highlightedProductIndex != null && products.isNotEmpty) {
          _openAddProductDialog(
            products[_highlightedProductIndex!.clamp(0, products.length - 1)],
            service.accentColor,
          );
        } else if (_isCheckoutHighlighted && _cartItems.isNotEmpty) {
          _openFinalOrderQrDialog(service.accentColor);
        }
        break;
      case LeapGestureType.swipeLeft:
        _cycleCategory(1);
        break;
      case LeapGestureType.swipeRight:
        _cycleCategory(-1);
        break;
      case LeapGestureType.swipeUp:
        if (widget.onNext != null) {
          _confirmExitIfCartNotEmpty(widget.onNext!);
        }
        break;
      case LeapGestureType.swipeDown:
        if (widget.onPrevious != null) {
          _confirmExitIfCartNotEmpty(widget.onPrevious!);
        }
        break;
      case LeapGestureType.tiltUp:
        _changeProductPage(1);
        break;
      case LeapGestureType.tiltDown:
        _changeProductPage(-1);
        break;
      case LeapGestureType.openHand:
      case LeapGestureType.closedFist:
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
        builder: (dialogContext) => AlertDialog(
          backgroundColor: const Color(0xFF0A1222),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFFFFCA28), width: 1.6),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                color: Color(0xFFFFCA28),
                size: 26,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  '¿Salir del Comedor?',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'Tienes productos en tu pedido. Si cambias de sección ahora, se perderá todo el carrito.',
            style: TextStyle(
              color: Color(0xFFE2E8F0),
              fontSize: 14,
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text(
                'Seguir pidiendo',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFFCA28),
                foregroundColor: const Color(0xFF08101E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'Salir y vaciar',
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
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
            final horizontalPadding = (constraints.maxWidth * 0.055)
                .clamp(16.0, 24.0)
                .toDouble();
            final iconSize = compact ? 40.0 : 54.0;
            final isKioskWide = constraints.maxWidth >= 900;

            return Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                compact ? 4 : 10,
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
                          onPressed: () => _confirmExitIfCartNotEmpty(widget.onReturnToHome),
                        ),
                      ),
                      const SizedBox(width: 8),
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
                    titleFontSize: compact ? 22 : 27,
                    subtitleFontSize: compact ? 12 : 13.5,
                  ),
                  SizedBox(height: compact ? 4 : 8),
                  if (_categories.isNotEmpty)
                    CafeteriaCategorySelector(
                      key: _pillsKey,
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
                                          fontSize: compact ? 19 : 23,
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
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            IconButton(
                                              onPressed: () => _changeProductPage(-1),
                                              icon: const Icon(Icons.chevron_left_rounded, color: Colors.white),
                                              tooltip: 'Página anterior',
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                              child: Text(
                                                '${_productPageIndex + 1} / $_productPageCount',
                                                style: TextStyle(
                                                  color: Colors.white.withValues(alpha: 0.9),
                                                  fontSize: compact ? 13 : 15,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            IconButton(
                                              onPressed: () => _changeProductPage(1),
                                              icon: const Icon(Icons.chevron_right_rounded, color: Colors.white),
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
                    SizedBox(height: compact ? 6 : 8),
                    _BottomOrderCheckoutBar(
                      key: _checkoutKey,
                      itemCount: _cartTotalCount,
                      formattedTotal: _formattedCartTotal,
                      accentColor: service.accentColor,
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
      case LeapGestureType.swipeUp:
        setState(() {
          if (_quantity < 9) _quantity++;
        });
        break;
      case LeapGestureType.swipeDown:
        setState(() {
          if (_quantity > 1) _quantity--;
        });
        break;
      case LeapGestureType.closedFist:
      case LeapGestureType.swipeRight:
        Navigator.of(context).pop();
        break;
      case LeapGestureType.pinch:
      case LeapGestureType.swipeLeft:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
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
    return Dialog(
      backgroundColor: const Color(0xFF0A1222),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: widget.accentColor, width: 1.6),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        widget.product.imageAsset,
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.product.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${widget.product.formattedPrice} · ${widget.product.calories}',
                            style: const TextStyle(
                              color: Color(0xFFFFE082),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (widget.existingQuantity > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Ya tienes ${widget.existingQuantity} en tu pedido',
                              style: const TextStyle(
                                color: Color(0xFF86EFAC),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  widget.product.description,
                  style: const TextStyle(
                    color: Color(0xFFF1F5F9),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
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
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111C33),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Cantidad',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Row(
                        children: [
                          _DialogStepButton(
                            icon: Icons.remove_rounded,
                            enabled: _quantity > 1,
                            onPressed: () => setState(() {
                              if (_quantity > 1) _quantity--;
                            }),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              '$_quantity',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                          _DialogStepButton(
                            icon: Icons.add_rounded,
                            enabled: _quantity < 9,
                            onPressed: () => setState(() {
                              if (_quantity < 9) _quantity++;
                            }),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SubtleCancelButton(
                        label: 'Cancelar',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: _SubtleConfirmButton(
                        label: 'Añadir · $_formattedLineTotal',
                        accentColor: widget.accentColor,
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
  final VoidCallback onCheckoutPressed;

  const _BottomOrderCheckoutBar({
    super.key,
    required this.itemCount,
    required this.formattedTotal,
    required this.accentColor,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xEC0A1222),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.accentColor.withValues(alpha: 0.80),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF16233B),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.shopping_bag_rounded,
                  size: 18,
                  color: widget.accentColor,
                ),
                const SizedBox(width: 6),
                Text(
                  '${widget.itemCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Tu pedido',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  widget.formattedTotal,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          MouseRegion(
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
              child: TextButton.icon(
                onPressed: widget.onCheckoutPressed,
                icon: const Icon(
                  Icons.qr_code_2_rounded,
                  size: 20,
                  color: Color(0xFF08101E),
                ),
                label: const Text(
                  'Finalizar pedido',
                  style: TextStyle(
                    color: Color(0xFF08101E),
                    fontSize: 14.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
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
    final isCompact = MediaQuery.sizeOf(context).width < 520;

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
                horizontal: isCompact ? 10 : 12,
                vertical: isCompact ? 8 : 10,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.asset(
                      widget.product.imageAsset,
                      width: isCompact ? 50 : 60,
                      height: isCompact ? 50 : 60,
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
                            fontSize: isCompact ? 14.5 : 16,
                            fontWeight: FontWeight.w800,
                            height: 1.15,
                          ),
                        ),
                        SizedBox(height: isCompact ? 2 : 3),
                        Text(
                          widget.product.description,
                          maxLines: isCompact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFE2E8F0),
                            fontSize: isCompact ? 12 : 12.5,
                            height: 1.2,
                          ),
                        ),
                        SizedBox(height: isCompact ? 3 : 4),
                        Text(
                          widget.product.allergens.isEmpty
                              ? '${widget.product.calories} · Sin alérgenos'
                              : '${widget.product.calories} · Alérgenos: ${widget.product.allergens.join(', ')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: const Color(0xFFFFE082),
                            fontSize: isCompact ? 11 : 12,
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
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2B1D04),
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: const Color(0xFFFFCA28),
                              width: 1.3,
                            ),
                          ),
                          child: Text(
                            widget.product.formattedPrice,
                            maxLines: 1,
                            style: const TextStyle(
                              color: Color(0xFFFFECB3),
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 5),
                        if (widget.quantityInCart > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF06291A),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFF00E676),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              '${widget.quantityInCart} uds',
                              maxLines: 1,
                              style: const TextStyle(
                                color: Color(0xFFB9F6CA),
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        else
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 13,
                                color: Color(0xFFCBD5E1),
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Añadir',
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                      ],
                    )
                  else
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (widget.quantityInCart > 0) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF06291A),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF00E676),
                                width: 1.4,
                              ),
                            ),
                            child: Text(
                              '${widget.quantityInCart} en pedido',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFB9F6CA),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ] else ...[
                          const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 15,
                                color: Color(0xFFCBD5E1),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Añadir',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                        ],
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
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFECB3),
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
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
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: border),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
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
  final VoidCallback onPressed;

  const _DialogStepButton({
    required this.icon,
    required this.enabled,
    required this.onPressed,
  });

  @override
  State<_DialogStepButton> createState() => _DialogStepButtonState();
}

class _DialogStepButtonState extends State<_DialogStepButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: widget.enabled ? widget.onPressed : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: !widget.enabled
                ? const Color(0xFF0B1426).withValues(alpha: 0.5)
                : _isHovered
                ? const Color(0xFF1F3154)
                : const Color(0xFF0B1426),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: !widget.enabled
                  ? Colors.white.withValues(alpha: 0.12)
                  : _isHovered
                  ? Colors.white.withValues(alpha: 0.65)
                  : Colors.white.withValues(alpha: 0.28),
              width: 1.4,
            ),
          ),
          child: Icon(
            widget.icon,
            color: widget.enabled
                ? Colors.white
                : Colors.white.withValues(alpha: 0.35),
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _SubtleCancelButton extends StatefulWidget {
  final String label;
  final VoidCallback onPressed;

  const _SubtleCancelButton({required this.label, required this.onPressed});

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
          color: _isHovered ? const Color(0xFF1A2947) : const Color(0xFF111C33),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isHovered
                ? Colors.white.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.28),
            width: 1.3,
          ),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Text(
            widget.label,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
        ),
      ),
    );
  }
}

class _SubtleConfirmButton extends StatefulWidget {
  final String label;
  final Color accentColor;
  final VoidCallback onPressed;

  const _SubtleConfirmButton({
    required this.label,
    required this.accentColor,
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
          borderRadius: BorderRadius.circular(14),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF08101E),
              fontWeight: FontWeight.w900,
              fontSize: 14,
            ),
          ),
        ),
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
          color: _isHovered ? const Color(0xCC16233B) : const Color(0x9908101E),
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

