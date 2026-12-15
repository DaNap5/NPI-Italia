import 'dart:async';

import 'package:flutter/material.dart';

import 'package:npi/miscellaneous/input/leap_event.dart';

enum TutorialMode { home, section }

class GestureTutorialOverlay extends StatefulWidget {
  final TutorialMode mode;
  final Stream<LeapEvent> leapEvents;
  final VoidCallback onDismiss;
  final VoidCallback onSkipAll;

  const GestureTutorialOverlay({
    super.key,
    required this.mode,
    required this.leapEvents,
    required this.onDismiss,
    required this.onSkipAll,
  });

  @override
  State<GestureTutorialOverlay> createState() => _GestureTutorialOverlayState();
}

class _GestureTutorialOverlayState extends State<GestureTutorialOverlay> {
  final GlobalKey _skipAllKey = GlobalKey();
  final GlobalKey _dismissKey = GlobalKey();
  bool _isSkipHighlighted = false;
  bool _isDismissHighlighted = false;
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

  Rect? _globalRectOf(GlobalKey key) {
    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize || !box.attached) return null;
    return box.localToGlobal(Offset.zero) & box.size;
  }

  void _handleLeapEvent(LeapEvent event) {
    if (!mounted) return;

    if (event is LeapHandTracking) {
      if (!event.isHandDetected) {
        if (_isSkipHighlighted || _isDismissHighlighted) {
          setState(() {
            _isSkipHighlighted = false;
            _isDismissHighlighted = false;
          });
        }
        return;
      }

      final size = MediaQuery.sizeOf(context);
      final pointer = Offset(
        event.normalizedX.clamp(0.0, 1.0) * size.width,
        event.normalizedY.clamp(0.0, 1.0) * size.height,
      );

      final skipRect = _globalRectOf(_skipAllKey)?.inflate(10);
      final dismissRect = _globalRectOf(_dismissKey)?.inflate(10);

      final nextSkip = skipRect != null && skipRect.contains(pointer);
      final nextDismiss =
          !nextSkip && dismissRect != null && dismissRect.contains(pointer);

      if (nextSkip != _isSkipHighlighted ||
          nextDismiss != _isDismissHighlighted) {
        setState(() {
          _isSkipHighlighted = nextSkip;
          _isDismissHighlighted = nextDismiss;
        });
      }
      return;
    }

    if (event is! LeapGestureDetected) return;

    if (event.gesture == LeapGestureType.closedFist) {
      widget.onSkipAll();
    } else if (event.gesture == LeapGestureType.pinch) {
      if (_isSkipHighlighted) {
        widget.onSkipAll();
      } else if (_isDismissHighlighted) {
        widget.onDismiss();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isPortrait = size.height > size.width;
    final isHome = widget.mode == TutorialMode.home;
    final accent = isHome ? const Color(0xFF64FFDA) : const Color.fromARGB(255, 254, 98, 26);

    final steps = isHome
        ? const [
            _TutorialStep(
              icon: Icons.pan_tool_outlined,
              title: 'Mano abierta',
              description:
                  'Coloca la mano sobre el sensor para mover el puntero por la pantalla.',
            ),
            _TutorialStep(
              icon: Icons.pinch_outlined,
              title: 'Pellizco (Pinch)',
              description:
                  'Junta el pulgar y el índice brevemente para abrir el servicio seleccionado.',
            ),
          ]
        : const [
            _TutorialStep(
              icon: Icons.swap_vert_rounded,
              title: 'Inclinación arriba / abajo',
              description:
                  'Inclina los dedos hacia arriba o abajo para cambiar de sección.',
            ),
            _TutorialStep(
              icon: Icons.swap_horiz_rounded,
              title: 'Inclinación lateral de palma',
              description:
                  'Gira la palma hacia la izquierda o derecha para cambiar de categoría.',
            ),
            _TutorialStep(
              icon: Icons.pinch_outlined,
              title: 'Pellizco (Pinch)',
              description:
                  'Selecciona tarjetas, botones y las flechas < > de paginación.',
            ),
            _TutorialStep(
              icon: Icons.back_hand_rounded,
              title: 'Puño cerrado',
              description:
                  'Mantén el puño cerrado para volver a la pantalla principal o cerrar diálogos.',
            ),
          ];

    return ColoredBox(
      color: const Color(0xD9040914),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: size.height * 0.90,
          ),
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: isPortrait ? 14 : 24,
              vertical: isPortrait ? 20 : 24,
            ),
            padding: EdgeInsets.all(isPortrait ? 22 : 26),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1222),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: accent, width: 2.0),
              boxShadow: const [
                BoxShadow(
                  color: Color(0xAA000000),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: isPortrait ? 44 : 40,
                        height: isPortrait ? 44 : 40,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Icon(
                          Icons.touch_app_rounded,
                          color: accent,
                          size: isPortrait ? 25 : 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          isHome
                              ? 'Guía rápida · Pantalla principal'
                              : 'Guía rápida · Navegación en secciones',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: isPortrait ? 22 : 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: isPortrait ? 16 : 14),
                  for (var i = 0; i < steps.length; i++) ...[
                    if (i > 0) SizedBox(height: isPortrait ? 12 : 10),
                    Container(
                      padding: EdgeInsets.all(isPortrait ? 14 : 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF111C33),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.20),
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: isPortrait ? 48 : 44,
                            height: isPortrait ? 48 : 44,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              steps[i].icon,
                              color: accent,
                              size: isPortrait ? 25 : 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  steps[i].title,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: isPortrait ? 16.5 : 15.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  steps[i].description,
                                  style: TextStyle(
                                    color: const Color(0xFFE2E8F0),
                                    fontSize: isPortrait ? 14 : 13,
                                    height: 1.35,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(height: isPortrait ? 16 : 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111C33).withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Text(
                      'Consejo: cierra el puño en cualquier momento para omitir todos los tutoriales.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: const Color(0xFFCBD5E1),
                        fontSize: isPortrait ? 13.5 : 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: isPortrait ? 18 : 16),
                  Row(
                    children: [
                      Expanded(
                        child: AnimatedContainer(
                          key: _skipAllKey,
                          duration: const Duration(milliseconds: 140),
                          decoration: BoxDecoration(
                            color: _isSkipHighlighted
                                ? const Color(0xFF243963)
                                : const Color(0xFF13203B),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _isSkipHighlighted
                                  ? accent
                                  : Colors.white.withValues(alpha: 0.38),
                              width: _isSkipHighlighted ? 2.0 : 1.5,
                            ),
                          ),
                          child: TextButton(
                            onPressed: widget.onSkipAll,
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(
                                vertical: isPortrait ? 18 : 14,
                                horizontal: 12,
                              ),
                            ),
                            child: Text(
                              'Ya conozco los gestos',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: isPortrait ? 16 : 14,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedContainer(
                          key: _dismissKey,
                          duration: const Duration(milliseconds: 140),
                          decoration: BoxDecoration(
                            color: _isDismissHighlighted
                                ? Color.alphaBlend(
                                    Colors.white.withValues(alpha: 0.18),
                                    accent,
                                  )
                                : accent,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: _isDismissHighlighted
                                  ? Colors.white
                                  : Colors.transparent,
                              width: 2.0,
                            ),
                          ),
                          child: TextButton(
                            onPressed: widget.onDismiss,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF08101E),
                              padding: EdgeInsets.symmetric(
                                vertical: isPortrait ? 18 : 14,
                                horizontal: 12,
                              ),
                            ),
                            child: Text(
                              'Entendido',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: isPortrait ? 17 : 15,
                              ),
                            ),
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

class _TutorialStep {
  final IconData icon;
  final String title;
  final String description;

  const _TutorialStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}
