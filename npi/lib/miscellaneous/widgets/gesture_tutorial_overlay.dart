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
    final isHome = widget.mode == TutorialMode.home;
    final accent = isHome ? const Color(0xFF64FFDA) : const Color(0xFFFFCA28);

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
      color: const Color(0xCC040914),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Container(
            margin: const EdgeInsets.all(24),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0A1222),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: accent, width: 1.8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x99000000),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.touch_app_rounded, color: accent, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isHome
                            ? 'Guía rápida · Pantalla principal'
                            : 'Guía rápida · Navegación en secciones',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF111C33),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(steps[i].icon, color: accent, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                steps[i].title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                steps[i].description,
                                style: const TextStyle(
                                  color: Color(0xFFCBD5E1),
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Text(
                  'Consejo: cierra el puño en cualquier momento para omitir todos los tutoriales.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: AnimatedContainer(
                        key: _skipAllKey,
                        duration: const Duration(milliseconds: 140),
                        decoration: BoxDecoration(
                          color: _isSkipHighlighted
                              ? const Color(0xFF1F3154)
                              : const Color(0xFF111C33),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _isSkipHighlighted
                                ? accent
                                : Colors.white.withValues(alpha: 0.30),
                            width: _isSkipHighlighted ? 2.0 : 1.3,
                          ),
                        ),
                        child: TextButton(
                          onPressed: widget.onSkipAll,
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 10,
                            ),
                          ),
                          child: const Text(
                            'Ya conozco los gestos',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 13.5,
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
                          borderRadius: BorderRadius.circular(14),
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
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                              horizontal: 10,
                            ),
                          ),
                          child: const Text(
                            'Entendido',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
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