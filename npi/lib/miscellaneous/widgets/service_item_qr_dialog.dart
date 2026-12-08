import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';
import '../models/service_section_category.dart';
import '../utils/open_external_url.dart';
import 'transport_map_flip_card.dart';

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
  bool _showMobilePreview = false;
  bool _tuiValidated = false;
  late final String _tuiValidationRef;
  StreamSubscription<LeapEvent>? _leapSub;

  @override
  void initState() {
    super.initState();
    final suffix = (DateTime.now().millisecondsSinceEpoch % 8999) + 1000;
    _tuiValidationRef = 'TUI-ETSIIT-$suffix';
    _leapSub = widget.leapEvents?.listen(_handleLeapEvent);
  }

  @override
  void dispose() {
    _leapSub?.cancel();
    super.dispose();
  }

  void _triggerTuiValidation() {
    if (_tuiValidated) return;
    setState(() {
      _tuiValidated = true;
    });
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted || event is! LeapGestureDetected) return;

    switch (event.gesture) {
      case LeapGestureType.closedFist:
        Navigator.of(context).maybePop();
        break;
      case LeapGestureType.swipeRight:
        if (_showMobilePreview) {
          setState(() => _showMobilePreview = false);
        } else {
          Navigator.of(context).maybePop();
        }
        break;
      case LeapGestureType.pinch:
      case LeapGestureType.swipeLeft:
      case LeapGestureType.swipeUp:
      case LeapGestureType.swipeDown:
      case LeapGestureType.tiltUp:
      case LeapGestureType.tiltDown:
      case LeapGestureType.openHand:
        break;
    }
  }

  String get _qrPayload {
    final baseUrl = widget.item.url ??
        'https://etsiit.ugr.es?servicio=${Uri.encodeComponent(widget.item.title)}';
    if (widget.item.isTuiActivation && _tuiValidated) {
      final parsed = Uri.parse(baseUrl);
      final updatedQuery = Map<String, String>.from(parsed.queryParameters)
        ..['tui_validada'] = '1'
        ..['sala'] = 'estudiantes_etsiit'
        ..['ref'] = _tuiValidationRef;
      return parsed.replace(queryParameters: updatedQuery).toString();
    }
    return baseUrl;
  }

  @override
  Widget build(BuildContext context) {
    final isTuiMode = widget.item.isTuiActivation;
    final hasTransportMap = widget.item.busStops.isNotEmpty;
    final isTransportMap = hasTransportMap && !_showMobilePreview;

    return Dialog(
      backgroundColor: const Color(0xFF0A1222),
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(26),
        side: BorderSide(
          color: _tuiValidated ? const Color(0xFF00E676) : widget.accentColor,
          width: 1.6,
        ),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isTransportMap ? 920 : 530,
          maxHeight: MediaQuery.sizeOf(context).height * 0.90,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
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
                      // Cabecera: Estado de registro/TUI + Sección
                      Row(
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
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
                                    size: 15,
                                    color: const Color(0xFF00E676),
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      isTuiMode
                                          ? (_tuiValidated
                                              ? 'TUI ACTIVADA · ACCESO LISTO'
                                              : 'VALIDACIÓN TUI VÍA QR (CON SESIÓN)')
                                          : 'CONSULTA SIN REGISTRO',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFB9F6CA),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF16233B),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                '${widget.serviceTitle} · ${widget.categoryTitle}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Layout 2 colonne per Trasporti (senza scroll)
                      if (isTransportMap)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: widget.accentColor
                                              .withValues(alpha: 0.16),
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(
                                            color: widget.accentColor
                                                .withValues(alpha: 0.70),
                                            width: 1.4,
                                          ),
                                        ),
                                        child: Icon(
                                          widget.item.icon,
                                          color: widget.accentColor,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.item.title,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 17.5,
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
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF111C33),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: Colors.white
                                            .withValues(alpha: 0.16),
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
                                        if (widget
                                            .item.location.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          _InfoDetailRow(
                                            icon: Icons.location_on_outlined,
                                            label: 'Ubicación',
                                            value: widget.item.location,
                                            accentColor: widget.accentColor,
                                          ),
                                        ],
                                        if (widget
                                            .item.contact.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          _InfoDetailRow(
                                            icon: Icons.info_outline_rounded,
                                            label: 'Referencia',
                                            value: widget.item.contact,
                                            accentColor: widget.accentColor,
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 9,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF2B1D04),
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: const Color(0xFFFFCA28),
                                        width: 1.4,
                                      ),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(
                                          Icons.flip_rounded,
                                          size: 17,
                                          color: Color(0xFFFFCA28),
                                        ),
                                        SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Toca el mapa para girar la tarjeta y ver los horarios',
                                            style: TextStyle(
                                              color: Color(0xFFFFECB3),
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              flex: 6,
                              child: TransportMapFlipCard(
                                mapImageAsset:
                                    'lib/miscellaneous/assets/etsiit_map.jpeg',
                                accentColor: widget.accentColor,
                                stops: widget.item.busStops,
                                schedules: widget.item.busSchedules,
                              ),
                            ),
                          ],
                        )
                      // Layout verticale per QR / TUI / Vista móvil
                      else ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color:
                                    widget.accentColor.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: widget.accentColor
                                      .withValues(alpha: 0.70),
                                  width: 1.4,
                                ),
                              ),
                              child: Icon(
                                widget.item.icon,
                                color: widget.accentColor,
                                size: 30,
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
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 19,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.item.subtitle,
                                    style: const TextStyle(
                                      color: Color(0xFFE2E8F0),
                                      fontSize: 13.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Datos prácticos (Horario, Ubicación, Contacto)
                        Container(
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
                        ),

                        if (widget.item.tip.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2B1D04),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFFFCA28),
                                width: 1.4,
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline_rounded,
                                  size: 17,
                                  color: Color(0xFFFFCA28),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    widget.item.tip,
                                    style: const TextStyle(
                                      color: Color(0xFFFFECB3),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),

                        // QR escaneable o vista previa móvil
                        if (!_showMobilePreview)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF111C33),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _tuiValidated
                                    ? const Color(0xFF00E676)
                                    : widget.accentColor
                                        .withValues(alpha: 0.65),
                                width: 1.4,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  isTuiMode
                                      ? (_tuiValidated
                                          ? 'TUI validada · Escanea el QR para abrir tu pase activo en el móvil'
                                          : 'Escanea el QR con tu móvil (con sesión UGR iniciada) para validar tu TUI')
                                      : 'Escanea el QR para llevar esta información en tu móvil',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: QrImageView(
                                    data: _qrPayload,
                                    version: QrVersions.auto,
                                    size: 168,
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
                                  style: const TextStyle(
                                    color: Color(0xFF93C5FD),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _tuiValidated
                                  ? const Color(0xFF06291A)
                                  : const Color(0xFF0F1B33),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _tuiValidated
                                    ? const Color(0xFF00E676)
                                    : widget.accentColor,
                                width: 1.5,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  isTuiMode
                                      ? (_tuiValidated
                                          ? 'TUI validada · Ref. $_tuiValidationRef'
                                          : 'Móvil del estudiante (sesión UGR iniciada)')
                                      : 'Vista rápida en el móvil del estudiante',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isTuiMode
                                      ? (_tuiValidated
                                          ? 'Acceso habilitado en la Sala de Estudiantes ETSIIT. Tu TUI ya está validada desde tu móvil.'
                                          : 'Al escanear el QR con tu cuenta UGR iniciada, puedes validar tu TUI directamente desde el móvil sin acercarla al tótem.')
                                      : '${widget.item.title}\n${widget.item.schedule}\n${widget.item.location}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Color(0xFFE2E8F0),
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                                if (isTuiMode && !_tuiValidated) ...[
                                  const SizedBox(height: 12),
                                  _DialogSolidButton(
                                    label: 'Validar TUI desde el móvil',
                                    accentColor: widget.accentColor,
                                    onPressed: _triggerTuiValidation,
                                  ),
                                ] else if (widget.item.url != null) ...[
                                  const SizedBox(height: 12),
                                  _DialogSolidButton(
                                    label: widget.item.actionLabel,
                                    accentColor: widget.accentColor,
                                    onPressed: () => openExternalUrl(
                                      context,
                                      Uri.parse(_qrPayload),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Botones inferiores siempre visibles
              Row(
                children: [
                  Expanded(
                    child: _DialogOutlineButton(
                      icon: _showMobilePreview
                          ? (hasTransportMap
                              ? Icons.map_rounded
                              : Icons.qr_code_2_rounded)
                          : Icons.smartphone_rounded,
                      label: _showMobilePreview
                          ? (hasTransportMap ? 'Ver mapa' : 'Ver código QR')
                          : 'Simular móvil',
                      onPressed: () => setState(() {
                        _showMobilePreview = !_showMobilePreview;
                      }),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DialogSolidButton(
                      label: 'Cerrar',
                      accentColor: widget.accentColor,
                      onPressed: () => Navigator.of(context).pop(),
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: accentColor),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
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

class _DialogOutlineButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _DialogOutlineButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_DialogOutlineButton> createState() => _DialogOutlineButtonState();
}

class _DialogOutlineButtonState extends State<_DialogOutlineButton> {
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
              ? const Color(0xFF1A2947)
              : const Color(0xFF111C33),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: _isHovered
                ? Colors.white.withValues(alpha: 0.65)
                : Colors.white.withValues(alpha: 0.28),
            width: 1.3,
          ),
        ),
        child: TextButton.icon(
          onPressed: widget.onPressed,
          icon: Icon(widget.icon, size: 18),
          label: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
          style: TextButton.styleFrom(
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          ),
        ),
      ),
    );
  }
}

class _DialogSolidButton extends StatefulWidget {
  final String label;
  final Color accentColor;
  final VoidCallback onPressed;

  const _DialogSolidButton({
    required this.label,
    required this.accentColor,
    required this.onPressed,
  });

  @override
  State<_DialogSolidButton> createState() => _DialogSolidButtonState();
}

class _DialogSolidButtonState extends State<_DialogSolidButton> {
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
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
          ),
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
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