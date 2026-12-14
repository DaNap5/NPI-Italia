import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';


class KioskScreensaverOverlay extends StatefulWidget {
  final VoidCallback onWake;
  final String ugrLogoAsset;

  const KioskScreensaverOverlay({
    super.key,
    required this.onWake,
    this.ugrLogoAsset = 'lib/miscellaneous/assets/ugrLogoAsset.jpg',
  });

  @override
  State<KioskScreensaverOverlay> createState() =>
      _KioskScreensaverOverlayState();
}

class _KioskScreensaverOverlayState extends State<KioskScreensaverOverlay>
    with TickerProviderStateMixin {
  static const double _badgeWidth = 230.0;
  static const double _badgeHeight = 76.0;

  final math.Random _rng = math.Random();
  late final AnimationController _bgController;
  late final AnimationController _noticeController;
  late final Ticker _dvdTicker;
  late Timer _clockTimer;
  DateTime _now = DateTime.now();

  // Stato fisica rimbalzo DVD + colore casuale HSL
  double _dvdX = 80.0;
  double _dvdY = 80.0;
  double _vx = 72.0; // px/s
  double _vy = 54.0; // px/s
  double _currentHue = 45.0;
  late Color _dvdColor;
  Duration _lastTick = Duration.zero;
  Size _viewportSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _currentHue = _rng.nextDouble() * 360.0;
    _dvdColor = _colorFromHue(_currentHue);

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    // Avviso gesti che compare e scompare dolcemente ogni ~7s
    _noticeController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 7),
    )..repeat();

    _dvdTicker = createTicker(_onDvdTick)..start();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

 Color _colorFromHue(double hue) {
    return HSLColor.fromAHSL(1.0, hue % 360.0, 0.95, 0.56).toColor();
  }

  static const List<Color> _dvdPalette = [
    Color(0xFFFF3B30), // Rosso
    Color(0xFF00E5FF), // Ciano
    Color(0xFFFFD60A), // Giallo
    Color(0xFF34C759), // Verde
    Color(0xFFFF2D92), // Magenta
    Color(0xFFFF9500), // Arancione
    Color(0xFF5E5CE6), // Indaco
  ];

  Color _nextRandomColor() {
    Color next;
    do {
      next = _dvdPalette[_rng.nextInt(_dvdPalette.length)];
    } while (next == _dvdColor);
    return next;
  }

  void _onDvdTick(Duration elapsed) {
    if (_viewportSize == Size.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    if (dt <= 0 || dt > 0.1) return;

    final maxX = math.max(0.0, _viewportSize.width - _badgeWidth);
    final maxY = math.max(0.0, _viewportSize.height - _badgeHeight);

    var nextX = _dvdX + _vx * dt;
    var nextY = _dvdY + _vy * dt;
    var bounced = false;

    if (nextX <= 0) {
      nextX = 0;
      _vx = _vx.abs();
      bounced = true;
    } else if (nextX >= maxX) {
      nextX = maxX;
      _vx = -_vx.abs();
      bounced = true;
    }

    if (nextY <= 0) {
      nextY = 0;
      _vy = _vy.abs();
      bounced = true;
    } else if (nextY >= maxY) {
      nextY = maxY;
      _vy = -_vy.abs();
      bounced = true;
    }

    setState(() {
      _dvdX = nextX;
      _dvdY = nextY;
      if (bounced) {
        _dvdColor = _nextRandomColor();
      }
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _dvdTicker.dispose();
    _bgController.dispose();
    _noticeController.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final h = _now.hour.toString().padLeft(2, '0');
    final m = _now.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  double _noticeOpacity(double value) {
    if (value < 0.18) return value / 0.18;
    if (value < 0.55) return 1.0;
    if (value < 0.72) return 1.0 - ((value - 0.55) / 0.17);
    return 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onWake,
      child: ColoredBox(
        color: Colors.black,
        child: LayoutBuilder(
          builder: (context, constraints) {
            _viewportSize = constraints.biggest;

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Sfondo ETSIIT con Ken Burns lento
                AnimatedBuilder(
                  animation: _bgController,
                  builder: (context, _) {
                    final t = _bgController.value * 2 * math.pi;
                    final bgScale = 1.08 + 0.04 * math.sin(t);
                    final bgDx = 18.0 * math.cos(t);
                    final bgDy = 12.0 * math.sin(t);

                    return ClipRect(
                      child: Opacity(
                        opacity: 0.20,
                        child: Transform.translate(
                          offset: Offset(bgDx, bgDy),
                          child: Transform.scale(
                            scale: bgScale,
                            child: Image.asset(
                              'lib/miscellaneous/assets/home_background.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // 2. Stemma UGR con rimbalzo DVD e colore casuale a ogni urto
                Positioned(
                  left: _dvdX,
                  top: _dvdY,
                  width: _badgeWidth,
                  height: _badgeHeight,
                  child: _DvdUgrLogo(
                    color: _dvdColor,
                    logoAsset: widget.ugrLogoAsset,
                  ),
                ),

                // 3. Orologio fisso al centro con micro-shift anti-burn-in e tinta morbida
                Center(
                  child: AnimatedBuilder(
                    animation: _bgController,
                    builder: (context, _) {
                      final t = _bgController.value * 2 * math.pi;
                      final microDx = 7.0 * math.sin(t);
                      final microDy = 5.0 * math.cos(t);
                      final clockColor = Color.lerp(
                        const Color(0xC8FFFFFF),
                        const Color(0xC8FFE082),
                        (math.sin(t) + 1) / 2,
                      )!;

                      return Transform.translate(
                        offset: Offset(microDx, microDy),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _formattedTime,
                              style: TextStyle(
                                color: clockColor,
                                fontSize: 88,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 3,
                                height: 1.0,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'ETSIIT · UNIVERSIDAD DE GRANADA',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: clockColor.withValues(alpha: 0.65),
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.2,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // 4. Avviso gesti che compare e scompare in basso
                SafeArea(
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: 36,
                        left: 24,
                        right: 24,
                      ),
                      child: AnimatedBuilder(
                        animation: _noticeController,
                        builder: (context, child) {
                          final opacity =
                              _noticeOpacity(_noticeController.value);
                          return Opacity(opacity: opacity, child: child);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xCC0A1222),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: const Color(0x8064FFDA),
                              width: 1.4,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                'lib/miscellaneous/assets/sensor_hand.png',
                                width: 32,
                                height: 32,
                                fit: BoxFit.contain,
                              ),
                              const SizedBox(width: 12),
                              const Flexible(
                                child: Text(
                                  'Acerca la mano al sensor o toca la pantalla para comenzar',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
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
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DvdUgrLogo extends StatelessWidget {
  final Color color;
  final String logoAsset;

  const _DvdUgrLogo({
    required this.color,
    required this.logoAsset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2.0),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.35),
            blurRadius: 14,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: ColorFiltered(
          colorFilter: ColorFilter.mode(color, BlendMode.multiply),
          child: Image.asset(
            logoAsset,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}