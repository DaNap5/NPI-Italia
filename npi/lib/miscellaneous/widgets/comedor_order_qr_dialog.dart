import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import '../models/comedor_cart_item.dart';
import '../services/kiosk_qr_server.dart';

class ComedorOrderQrDialog extends StatefulWidget {
  final List<ComedorCartItem> items;
  final Color accentColor;
  final KioskQrServer qrServer;
  final Stream<LeapEvent> leapEvents;
  final ValueChanged<List<ComedorCartItem>> onCartUpdated;
  final VoidCallback onOrderCompleted;

  const ComedorOrderQrDialog({
    super.key,
    required this.items,
    required this.accentColor,
    required this.qrServer,
    required this.leapEvents,
    required this.onCartUpdated,
    required this.onOrderCompleted,
  });

  @override
  State<ComedorOrderQrDialog> createState() => _ComedorOrderQrDialogState();
}

class _ComedorOrderQrDialogState extends State<ComedorOrderQrDialog> {
  late List<ComedorCartItem> _items;
  bool _isTakeaway = false;
  late final String _orderCode;
  StreamSubscription<LeapEvent>? _leapSub;

  @override
  void initState() {
    super.initState();
    _items = List<ComedorCartItem>.of(widget.items);
    final suffix = (DateTime.now().millisecondsSinceEpoch % 899) + 100;
    _orderCode = 'UGR-$suffix';
    _leapSub = widget.leapEvents.listen(_handleLeapEvent);
  }

  @override
  void dispose() {
    _leapSub?.cancel();
    super.dispose();
  }

  void _updateItemQuantity(int index, int delta) {
    final current = _items[index];
    final nextQty = current.quantity + delta;
    setState(() {
      if (nextQty <= 0) {
        _items.removeAt(index);
      } else if (nextQty <= 9) {
        _items[index] = current.copyWith(quantity: nextQty);
      }
    });
    widget.onCartUpdated(List<ComedorCartItem>.unmodifiable(_items));
    if (_items.isEmpty && mounted) {
      Navigator.of(context).pop();
    }
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.closedFist:
        Navigator.of(context).maybePop();
        break;
      case LeapGestureType.pinch:
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeRight:
      case LeapGestureType.swipeUp:
      case LeapGestureType.swipeDown:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
      case LeapGestureType.tiltLeft:
      case LeapGestureType.tiltRight:
      case LeapGestureType.openHand:
        break;
    }
  }

  double get _totalPrice =>
      _items.fold<double>(0, (sum, item) => sum + item.subtotal);

  int get _totalCount =>
      _items.fold<int>(0, (sum, item) => sum + item.quantity);

  String get _formattedTotal =>
      '${_totalPrice.toStringAsFixed(2).replaceAll('.', ',')} €';

  List<String> get _combinedAllergens {
    final set = <String>{};
    for (final item in _items) {
      set.addAll(item.product.allergens);
    }
    return set.toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return const SizedBox.shrink();
    }

    final size = MediaQuery.sizeOf(context);
    final isPortrait = size.height > size.width;
    final orderUri = widget.qrServer.buildCartOrderUri(
      orderCode: _orderCode,
      items: _items,
      isTakeaway: _isTakeaway,
    );
    final allergens = _combinedAllergens;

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
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF06291A),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF00E676),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.no_accounts_rounded,
                              size: isPortrait ? 18 : 16,
                              color: const Color(0xFF00E676),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'PEDIDO COMPLETO SIN REGISTRO',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(0xFFB9F6CA),
                                  fontSize: isPortrait ? 13 : 12,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16233B),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Text(
                          'Turno #$_orderCode',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isPortrait ? 14 : 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Tu pedido',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isPortrait ? 26 : 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Revisa tus productos y escanea el QR final para pagar sin cuenta',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: isPortrait ? 16 : 14.5,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _KioskOptionTile(
                        icon: Icons.restaurant_rounded,
                        label: 'Tomar aquí',
                        selected: !_isTakeaway,
                        isPortrait: isPortrait,
                        accentColor: widget.accentColor,
                        onTap: () => setState(() {
                          _isTakeaway = false;
                        }),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _KioskOptionTile(
                        icon: Icons.shopping_bag_outlined,
                        label: 'Para llevar',
                        selected: _isTakeaway,
                        isPortrait: isPortrait,
                        accentColor: widget.accentColor,
                        onTap: () => setState(() {
                          _isTakeaway = true;
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: EdgeInsets.all(isPortrait ? 16 : 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111C33),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.20),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < _items.length; i++) ...[
                        if (i > 0)
                          Divider(
                            color: Colors.white.withValues(alpha: 0.12),
                            height: 18,
                          ),
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: Image.asset(
                                _items[i].product.imageAsset,
                                width: isPortrait ? 60 : 52,
                                height: isPortrait ? 60 : 52,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _items[i].product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isPortrait ? 17.5 : 15.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${_items[i].product.formattedPrice} / ud. · ${_items[i].formattedSubtotal}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: const Color(0xFFFFE082),
                                      fontSize: isPortrait ? 14.5 : 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            _MiniQtyButton(
                              icon: _items[i].quantity == 1
                                  ? Icons.delete_outline_rounded
                                  : Icons.remove_rounded,
                              tooltip: _items[i].quantity == 1
                                  ? 'Eliminar producto'
                                  : 'Reducir cantidad',
                              isPortrait: isPortrait,
                              onPressed: () => _updateItemQuantity(i, -1),
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isPortrait ? 14 : 12,
                              ),
                              child: Text(
                                '${_items[i].quantity}',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isPortrait ? 26 : 21,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            _MiniQtyButton(
                              icon: Icons.add_rounded,
                              tooltip: 'Aumentar cantidad',
                              isPortrait: isPortrait,
                              onPressed: () => _updateItemQuantity(i, 1),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: isPortrait ? 16 : 14,
                          vertical: isPortrait ? 14 : 12,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A1222),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                'Total ($_totalCount ${_totalCount == 1 ? 'artículo' : 'artículos'})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: isPortrait ? 18 : 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              _formattedTotal,
                              style: TextStyle(
                                color: widget.accentColor,
                                fontSize: isPortrait ? 26 : 23,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (allergens.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2B1D04),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: const Color(0xFFFFCA28),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.warning_amber_rounded,
                          size: 19,
                          color: Color(0xFFFFCA28),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Alérgenos en el pedido: ${allergens.join(', ')}',
                            style: TextStyle(
                              color: const Color(0xFFFFECB3),
                              fontSize: isPortrait ? 14.5 : 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: EdgeInsets.all(isPortrait ? 18 : 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF111C33),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: widget.accentColor.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Escanea el QR con tu móvil para completar el pedido',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: isPortrait ? 16.5 : 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: QrImageView(
                          data: orderUri.toString(),
                          version: QrVersions.auto,
                          size: isPortrait ? 190 : 170,
                          backgroundColor: Colors.white,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: Color(0xFF08101E),
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Color(0xFF08101E),
                          ),
                          semanticsLabel:
                              'Código QR del pedido completo sin iniciar sesión',
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Wrap(
                        alignment: WrapAlignment.spaceEvenly,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          _KioskStepBadge(step: '1', text: 'Escanea QR'),
                          _KioskStepBadge(step: '2', text: 'Paga sin cuenta'),
                          _KioskStepBadge(step: '3', text: 'Recoge en barra'),
                        ],
                      ),
                    ],
                  ),
                )
              else
                _InAppMobileTicketPreview(
                  orderCode: _orderCode,
                  totalCount: _totalCount,
                  isTakeaway: _isTakeaway,
                  formattedTotal: _formattedTotal,
                  accentColor: widget.accentColor,
                  confirmed: _mobileConfirmed,
                  onConfirm: () => setState(() => _mobileConfirmed = true),
                  onFinishAndReset: () {
                    widget.onOrderCompleted();
                    Navigator.of(context).pop();
                  },
                ),

              const SizedBox(height: 14),

              // Acciones inferiores
              Row(
                children: [
                  Expanded(
                    child: _SubtleSolidButton(
                      label: _mobileConfirmed
                          ? 'Nuevo pedido'
                          : 'Seguir añadiendo',
                      accentColor: widget.accentColor,
                      onPressed: () {
                        if (_mobileConfirmed) {
                          widget.onOrderCompleted();
                        }
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InAppMobileTicketPreview extends StatelessWidget {
  final String orderCode;
  final int totalCount;
  final bool isTakeaway;
  final String formattedTotal;
  final Color accentColor;
  final bool confirmed;
  final VoidCallback onConfirm;
  final VoidCallback onFinishAndReset;

  const _InAppMobileTicketPreview({
    required this.orderCode,
    required this.totalCount,
    required this.isTakeaway,
    required this.formattedTotal,
    required this.accentColor,
    required this.confirmed,
    required this.onConfirm,
    required this.onFinishAndReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F1B33),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: confirmed ? const Color(0xFF00E676) : accentColor,
          width: 1.6,
        ),
      ),
      child: confirmed
          ? Column(
              children: [
                const Text(
                  'NÚMERO DE RECOGIDA EN BARRA',
                  style: TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  orderCode,
                  style: const TextStyle(
                    color: Color(0xFF86EFAC),
                    fontSize: 34,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$totalCount artículos · ${isTakeaway ? 'Para llevar' : 'Tomar aquí'} ($formattedTotal)',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 22),
                _SubtleSolidButton(
                  label: 'Seguir añadiendo',
                  accentColor: widget.accentColor,
                  isPortrait: isPortrait,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _KioskStepBadge extends StatelessWidget {
  final String step;
  final String text;

  const _KioskStepBadge({required this.step, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: const Color(0xFFFFBE47),
          child: Text(
            step,
            style: const TextStyle(
              color: Color(0xFF08101E),
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Color(0xFFE2E8F0),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _KioskOptionTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final bool isPortrait;
  final Color accentColor;
  final VoidCallback onTap;

  const _KioskOptionTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isPortrait,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_KioskOptionTile> createState() => _KioskOptionTileState();
}

class _KioskOptionTileState extends State<_KioskOptionTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: EdgeInsets.symmetric(
            vertical: widget.isPortrait ? 24 : 18,
            horizontal: 16,
          ),
          decoration: BoxDecoration(
            color: widget.selected
                ? widget.accentColor
                : _isHovered
                    ? const Color(0xFF1F3154)
                    : const Color(0xFF14223D),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: widget.selected
                  ? widget.accentColor
                  : _isHovered
                      ? widget.accentColor.withValues(alpha: 0.78)
                      : Colors.white.withValues(alpha: 0.40),
              width: 1.8,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: widget.isPortrait ? 28 : 23,
                color: widget.selected
                    ? const Color(0xFF08101E)
                    : Colors.white,
              ),
              const SizedBox(width: 9),
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: widget.selected
                        ? const Color(0xFF08101E)
                        : Colors.white,
                    fontSize: widget.isPortrait ? 21 : 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniQtyButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final bool isPortrait;
  final VoidCallback onPressed;

  const _MiniQtyButton({
    required this.icon,
    required this.tooltip,
    required this.isPortrait,
    required this.onPressed,
  });

  @override
  State<_MiniQtyButton> createState() => _MiniQtyButtonState();
}

class _MiniQtyButtonState extends State<_MiniQtyButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final dim = widget.isPortrait ? 76.0 : 62.0;

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: dim,
            height: dim,
            decoration: BoxDecoration(
              color: _isHovered
                  ? const Color(0xFF243963)
                  : const Color(0xFF13203B),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _isHovered
                    ? Colors.white.withValues(alpha: 0.78)
                    : Colors.white.withValues(alpha: 0.42),
                width: 1.8,
              ),
            ),
            child: Icon(
              widget.icon,
              color: Colors.white,
              size: widget.isPortrait ? 38 : 30,
            ),
          ),
        ),
      ),
    );
  }
}

class _SubtleSolidButton extends StatefulWidget {
  final String label;
  final Color accentColor;
  final bool isPortrait;
  final VoidCallback onPressed;

  const _SubtleSolidButton({
    required this.label,
    required this.accentColor,
    required this.isPortrait,
    required this.onPressed,
  });

  @override
  State<_SubtleSolidButton> createState() => _SubtleSolidButtonState();
}

class _SubtleSolidButtonState extends State<_SubtleSolidButton> {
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
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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
