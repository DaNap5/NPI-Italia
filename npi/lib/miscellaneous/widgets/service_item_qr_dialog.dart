import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import '../models/service_section_category.dart';
import '../services/tui_validation_server.dart';
import 'transport_map_flip_card.dart';

enum _DialogLeapTarget { mapCard, closeButton }

class ServiceItemQrDialog extends StatefulWidget {
  final String serviceTitle;
  final String categoryTitle;
  final ServiceSectionItem item;
  final Color accentColor;
  final Stream<LeapEvent>? leapEvents;

  const ServiceItemQrDialog({
    super.key,
    required this.serviceTitle,
    required this.categoryTitle,
    required this.item,
    required this.accentColor,
    this.leapEvents,
  });

  @override
  State<ServiceItemQrDialog> createState() => _ServiceItemQrDialogState();
}

class _ServiceItemQrDialogState extends State<ServiceItemQrDialog> {
  final TuiValidationServer _tuiServer = TuiValidationServer();
  final GlobalKey _mapCardKey = GlobalKey();
  final GlobalKey _closeButtonKey = GlobalKey();

  bool _tuiValidated = false;
  String? _validatedUsername;
  String? _tuiQrPayload;
  bool _showTransportSchedule = false;
  bool _didClose = false;
  _DialogLeapTarget? _leapHoveredTarget;
  late final String _tuiValidationRef;
  StreamSubscription<LeapEvent>? _leapSub;
  DateTime _lastFlipAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    final suffix = (DateTime.now().millisecondsSinceEpoch % 8999) + 1000;
    _tuiValidationRef = 'TUI-ETSIIT-$suffix';
    _leapSub = widget.leapEvents?.listen(_handleLeapEvent);
    if (widget.item.isTuiActivation) {
      _startTuiServer();
    }
  }

  Future<void> _startTuiServer() async {
    final payload = await _tuiServer.start(
      expectedRef: _tuiValidationRef,
      onValidated: (username) {
        if (!mounted) return;
        setState(() {
          _tuiValidated = true;
          _validatedUsername = username;
        });
      },
    );
    if (!mounted) return;
    setState(() => _tuiQrPayload = payload);
  }

  @override
  void dispose() {
    _leapSub?.cancel();
    unawaited(_tuiServer.dispose());
    super.dispose();
  }

  void _closeDialog() {
    if (_didClose || !mounted) return;
    _didClose = true;
    Navigator.of(context).maybePop();
  }

  void _toggleTransportSchedule() {
    if (!mounted) return;
    final now = DateTime.now();
    if (now.difference(_lastFlipAt) < const Duration(milliseconds: 450)) {
      return;
    }
    _lastFlipAt = now;
    setState(() => _showTransportSchedule = !_showTransportSchedule);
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
        if (_leapHoveredTarget != null) {
          setState(() => _leapHoveredTarget = null);
        }
        return;
      }

      final screenSize = MediaQuery.sizeOf(context);
      final pointer = Offset(
        event.normalizedX.clamp(0.0, 1.0) * screenSize.width,
        event.normalizedY.clamp(0.0, 1.0) * screenSize.height,
      );

      final closeRect = _globalRectOf(_closeButtonKey)?.inflate(10);
      final mapRect = widget.item.busStops.isNotEmpty
          ? _globalRectOf(_mapCardKey)?.inflate(8)
          : null;

      _DialogLeapTarget? nextTarget;
      if (closeRect != null && closeRect.contains(pointer)) {
        nextTarget = _DialogLeapTarget.closeButton;
      } else if (mapRect != null && mapRect.contains(pointer)) {
        nextTarget = _DialogLeapTarget.mapCard;
      }

      if (_leapHoveredTarget != nextTarget) {
        setState(() => _leapHoveredTarget = nextTarget);
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.pinch:
        if (_leapHoveredTarget == _DialogLeapTarget.closeButton) {
          _closeDialog();
        } else if (_leapHoveredTarget == _DialogLeapTarget.mapCard) {
          _toggleTransportSchedule();
        }
        break;
      case LeapGestureType.closedFist:
        _closeDialog();
        break;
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

  String get _qrPayload {
    if (widget.item.isTuiActivation) {
      return _tuiQrPayload ?? 'npi-tui://validate?ref=$_tuiValidationRef';
    }
    return widget.item.url ??
        'https://etsiit.ugr.es?servicio=${Uri.encodeComponent(widget.item.title)}';
  }

  Widget _buildHeaderBadges(
    BuildContext context, {
    required bool isTuiMode,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF06291A),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: const Color(0xFF00E676),
                width: 1.4,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isTuiMode
                      ? Icons.credit_card_rounded
                      : Icons.no_accounts_rounded,
                  size: 17,
                  color: const Color(0xFF00E676),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    isTuiMode
                        ? (_tuiValidated
                              ? 'TUI ACTIVADA · ACCESO LISTO'
                              : 'VALIDACIÓN TUI VÍA QR (CON SESIÓN)')
                        : 'CONSULTA SIN REGISTRO',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFB9F6CA),
                      fontSize: 13.5,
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF16233B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: Text(
              '${widget.serviceTitle} · ${widget.categoryTitle}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelLarge?.copyWith(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemHeader(
    BuildContext context, {
    required bool isPortrait,
    required bool allowFullSubtitle,
  }) {
    final textTheme = Theme.of(context).textTheme;
    final boxDim = isPortrait ? 62.0 : 54.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: boxDim,
          height: boxDim,
          decoration: BoxDecoration(
            color: widget.accentColor.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: widget.accentColor.withValues(alpha: 0.70),
              width: 1.5,
            ),
          ),
          child: Icon(
            widget.item.icon,
            color: widget.accentColor,
            size: isPortrait ? 32 : 28,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleLarge?.copyWith(
                  color: Colors.white,
                  fontSize: isPortrait ? 24 : 21,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.item.subtitle,
                maxLines: allowFullSubtitle ? null : 2,
                overflow: allowFullSubtitle
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFFE2E8F0),
                  fontSize: isPortrait ? 16.5 : 15,
                  height: 1.32,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF111C33),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
        ),
      ),
      child: Column(
        children: [
          if (widget.item.schedule.isNotEmpty)
            _InfoDetailRow(
              icon: Icons.schedule_rounded,
              label: 'Horario',
              value: widget.item.schedule,
              accentColor: widget.accentColor,
            ),
          if (widget.item.location.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoDetailRow(
              icon: Icons.location_on_outlined,
              label: 'Ubicación',
              value: widget.item.location,
              accentColor: widget.accentColor,
            ),
          ],
          if (widget.item.contact.isNotEmpty) ...[
            const SizedBox(height: 10),
            _InfoDetailRow(
              icon: Icons.info_outline_rounded,
              label: 'Referencia',
              value: widget.item.contact,
              accentColor: widget.accentColor,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTransportFlipHint(BuildContext context, bool isPortrait) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF2B1D04),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFFFCA28),
          width: 1.4,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.flip_rounded,
            size: 20,
            color: Color(0xFFFFCA28),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _showTransportSchedule
                  ? 'Toca la tarjeta para volver al mapa interactivo'
                  : 'Toca el mapa para girar la tarjeta y ver los horarios',
              style: textTheme.bodyMedium?.copyWith(
                color: const Color(0xFFFFECB3),
                fontSize: isPortrait ? 15 : 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransportSection(
    BuildContext context, {
    required bool stackVertically,
    required bool isPortrait,
  }) {
    final mapCard = TransportMapFlipCard(
      key: _mapCardKey,
      mapImageAsset: 'lib/miscellaneous/assets/etsiit_map.jpeg',
      accentColor: widget.accentColor,
      stops: widget.item.busStops,
      schedules: widget.item.busSchedules,
      showSchedule: _showTransportSchedule,
      isHighlighted: _leapHoveredTarget == _DialogLeapTarget.mapCard,
      onToggle: _toggleTransportSchedule,
    );

    if (stackVertically) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildItemHeader(
            context,
            isPortrait: isPortrait,
            allowFullSubtitle: true,
          ),
          const SizedBox(height: 14),
          _buildDetailsCard(),
          const SizedBox(height: 12),
          _buildTransportFlipHint(context, isPortrait),
          const SizedBox(height: 14),
          mapCard,
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildItemHeader(
                context,
                isPortrait: false,
                allowFullSubtitle: false,
              ),
              const SizedBox(height: 14),
              _buildDetailsCard(),
              const SizedBox(height: 12),
              _buildTransportFlipHint(context, false),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 6,
          child: mapCard,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTuiMode = widget.item.isTuiActivation;
    final isTransportMap = widget.item.busStops.isNotEmpty;
    final screenSize = MediaQuery.sizeOf(context);
    final isPortrait = screenSize.height > screenSize.width;
    final stackTransportVertically = isPortrait || screenSize.width < 760;
    final textTheme = Theme.of(context).textTheme;

    return Dialog(
      backgroundColor: const Color(0xFF0A1222),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isPortrait ? 14 : 20,
        vertical: isPortrait ? 16 : 18,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: BorderSide(
          color: _tuiValidated ? const Color(0xFF00E676) : widget.accentColor,
          width: 1.8,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isTransportMap ? 980 : 680,
          maxHeight: screenSize.height * 0.94,
        ),
        child: Padding(
          padding: EdgeInsets.all(isPortrait ? 22 : 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildHeaderBadges(context, isTuiMode: isTuiMode),
                      const SizedBox(height: 16),
                      if (isTransportMap)
                        _buildTransportSection(
                          context,
                          stackVertically: stackTransportVertically,
                          isPortrait: isPortrait,
                        )
                      else ...[
                        _buildItemHeader(
                          context,
                          isPortrait: isPortrait,
                          allowFullSubtitle: true,
                        ),
                        const SizedBox(height: 14),
                        _buildDetailsCard(),
                        if (widget.item.tip.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B1D04),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFFFCA28),
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 20,
                                  color: Color(0xFFFFCA28),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    widget.item.tip,
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: const Color(0xFFFFECB3),
                                      fontSize: isPortrait ? 14.5 : 13.5,
                                      fontWeight: FontWeight.w700,
                                      height: 1.25,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111C33),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: _tuiValidated
                                  ? const Color(0xFF00E676)
                                  : widget.accentColor.withValues(alpha: 0.65),
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                isTuiMode
                                    ? (_tuiValidated
                                          ? 'TUI validada para ${_validatedUsername ?? "estudiante"} · Acceso habilitado'
                                          : 'Escanea este QR desde la app NPI (con tu sesión iniciada) para validar tu TUI')
                                    : 'Escanea el QR para llevar esta información en tu móvil',
                                textAlign: TextAlign.center,
                                style: textTheme.titleSmall?.copyWith(
                                  color: Colors.white,
                                  fontSize: isPortrait ? 16 : 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(22),
                                ),
                                child: QrImageView(
                                  data: _qrPayload,
                                  version: QrVersions.auto,
                                  size: isPortrait ? 192 : 168,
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
                                      'Código QR oficial para ${widget.item.title}',
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _qrPayload,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF93C5FD),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _DialogSolidButton(
                key: _closeButtonKey,
                label: 'Cerrar',
                accentColor: widget.accentColor,
                isHighlighted:
                    _leapHoveredTarget == _DialogLeapTarget.closeButton,
                onPressed: _closeDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;

  const _InfoDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.sizeOf(context).height > MediaQuery.sizeOf(context).width;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 21, color: accentColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.labelMedium?.copyWith(
                  color: const Color(0xFFCBD5E1),
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontSize: isPortrait ? 16.5 : 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DialogSolidButton extends StatefulWidget {
  final String label;
  final Color accentColor;
  final bool isHighlighted;
  final VoidCallback onPressed;

  const _DialogSolidButton({
    super.key,
    required this.label,
    required this.accentColor,
    this.isHighlighted = false,
    required this.onPressed,
  });

  @override
  State<_DialogSolidButton> createState() => _DialogSolidButtonState();
}

class _DialogSolidButtonState extends State<_DialogSolidButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isPortrait = size.height > size.width;
    final active = _isHovered || widget.isHighlighted;
    final textTheme = Theme.of(context).textTheme;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        decoration: BoxDecoration(
          color: active
              ? Color.alphaBlend(
                  Colors.white.withValues(alpha: 0.14),
                  widget.accentColor,
                )
              : widget.accentColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? Colors.white : Colors.transparent,
            width: 2.2,
          ),
        ),
        child: TextButton(
          onPressed: widget.onPressed,
          style: TextButton.styleFrom(
            padding: EdgeInsets.symmetric(
              vertical: isPortrait ? 24 : 18,
              horizontal: 20,
            ),
          ),
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              color: const Color(0xFF08101E),
              fontWeight: FontWeight.w900,
              fontSize: isPortrait ? 24 : 19,
            ),
          ),
        ),
      ),
    );
  }
}