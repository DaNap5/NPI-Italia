import 'dart:math' as math;
import 'package:flutter/material.dart';

enum SectionBackgroundTheme {
  comedor,
  asistencia,
  transporte,
  deporte,
}

SectionBackgroundTheme sectionThemeFromServiceId(String serviceId) {
  switch (serviceId.toLowerCase().trim()) {
    case 'support':
    case 'asistencia':
    case 'assistance':
      return SectionBackgroundTheme.asistencia;
    case 'transport':
    case 'transporte':
    case 'mobility':
      return SectionBackgroundTheme.transporte;
    case 'sports':
    case 'sport':
    case 'deporte':
    case 'deportes':
      return SectionBackgroundTheme.deporte;
    case 'cafeteria':
    case 'comedor':
    default:
      return SectionBackgroundTheme.comedor;
  }
}

class ComedorBackground extends StatefulWidget {
  final Widget child;
  final Color glowColor;
  final SectionBackgroundTheme theme;

  const ComedorBackground({
    super.key,
    required this.child,
    this.glowColor = const Color(0xFFFFC45C),
    this.theme = SectionBackgroundTheme.comedor,
  });

  @override
  State<ComedorBackground> createState() => _ComedorBackgroundState();
}

class _ComedorBackgroundState extends State<ComedorBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0B1426),
            Color(0xFF060B14),
          ],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _DynamicSectionPainter(
                    progress: _controller.value,
                    accentColor: widget.glowColor,
                    theme: widget.theme,
                  ),
                );
              },
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _DynamicSectionPainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final SectionBackgroundTheme theme;

  const _DynamicSectionPainter({
    required this.progress,
    required this.accentColor,
    required this.theme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    switch (theme) {
      case SectionBackgroundTheme.comedor:
        _paintComedor(canvas, size, t);
        break;
      case SectionBackgroundTheme.asistencia:
        _paintAsistencia(canvas, size, t);
        break;
      case SectionBackgroundTheme.transporte:
        _paintTransporte(canvas, size, t);
        break;
      case SectionBackgroundTheme.deporte:
        _paintDeporte(canvas, size, t);
        break;
    }
  }

  // 1. Comedor: onde morbide ascendenti + anelli orbitali caldi
  void _paintComedor(Canvas canvas, Size size, double t) {
    for (int i = 0; i < 8; i++) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.15
        ..color = accentColor.withValues(alpha: 0.09 + (i % 3) * 0.035);

      final path = Path();
      final baseY = size.height * (0.22 + i * 0.09);
      path.moveTo(0, baseY);

      for (double x = 0; x <= size.width; x += 26) {
        final nx = x / size.width;
        final dy = math.sin(nx * math.pi * 2.2 + t + i * 0.5) * 24.0 +
            math.cos(nx * math.pi * 1.4 - t * 0.5) * 12.0;
        path.lineTo(x, baseY + dy);
      }
      canvas.drawPath(path, paint);
    }

    final centers = [
      Offset(size.width * 0.16, size.height * 0.32),
      Offset(size.width * 0.84, size.height * 0.68),
    ];
    for (int c = 0; c < centers.length; c++) {
      final center = centers[c];
      for (int r = 1; r <= 3; r++) {
        final radius = 48.0 * r + math.sin(t + r + c) * 6.0;
        final ringPaint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0
          ..color = accentColor.withValues(alpha: 0.18 - r * 0.04);
        canvas.drawCircle(center, radius, ringPaint);

        final angle = t * (c == 0 ? 1 : -1) + r * 1.3;
        final sat = Offset(
          center.dx + math.cos(angle) * radius,
          center.dy + math.sin(angle) * radius,
        );
        canvas.drawCircle(
          sat,
          2.4,
          Paint()..color = accentColor.withValues(alpha: 0.35),
        );
      }
    }
  }

  // 2. Asistencia: costellazione di nodi connessi + onde radar contactless TUI
  void _paintAsistencia(Canvas canvas, Size size, double t) {
    final pulseOrigins = [
      Offset(size.width * 0.14, size.height * 0.28),
      Offset(size.width * 0.86, size.height * 0.72),
    ];
    for (int o = 0; o < pulseOrigins.length; o++) {
      for (int k = 0; k < 4; k++) {
        final phase = (progress + k * 0.25 + o * 0.5) % 1.0;
        final radius = 24.0 + phase * 185.0;
        final alpha = (1.0 - phase) * 0.20;
        canvas.drawCircle(
          pulseOrigins[o],
          radius,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = accentColor.withValues(alpha: alpha),
        );
      }
    }

    const nodeCount = 20;
    final nodes = <Offset>[];
    for (int i = 0; i < nodeCount; i++) {
      final ax = ((i * 0.6180339) % 1.0) * size.width;
      final ay = (((i * 0.3819660) + (i / nodeCount)) % 1.0) * size.height;
      final orbit = 16.0 + (i % 4) * 6.0;
      nodes.add(
        Offset(
          ax + math.cos(t + i * 0.8) * orbit,
          ay + math.sin(t + i * 0.8) * orbit,
        ),
      );
    }

    final maxDist = math.min(size.width, size.height) * 0.25;
    final linkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    for (int i = 0; i < nodes.length; i++) {
      for (int j = i + 1; j < nodes.length; j++) {
        final d = (nodes[i] - nodes[j]).distance;
        if (d < maxDist) {
          linkPaint.color =
              accentColor.withValues(alpha: (1.0 - d / maxDist) * 0.22);
          canvas.drawLine(nodes[i], nodes[j], linkPaint);
        }
      }
    }

    final dotPaint = Paint()..color = accentColor.withValues(alpha: 0.36);
    for (final n in nodes) {
      canvas.drawCircle(n, 2.3, dotPaint);
    }
  }

  // 3. Transporte: griglia urbana + linee metro/bus con impulsi direzionali
  void _paintTransporte(Canvas canvas, Size size, double t) {
    const step = 56.0;
    final drift = progress * step;
    final gridPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..color = const Color(0xFF94A3B8).withValues(alpha: 0.055);

    for (double x = -step + drift; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final trackYs = [0.22, 0.38, 0.56, 0.74, 0.88];
    for (int i = 0; i < trackYs.length; i++) {
      final y = size.height * trackYs[i];
      final direction = i.isEven ? 1.0 : -1.0;

      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        Paint()
          ..strokeWidth = 1.0
          ..color = accentColor.withValues(alpha: 0.12),
      );

      for (int s = 1; s <= 3; s++) {
        final sx = size.width * (s * 0.25 + (i.isEven ? 0.04 : -0.04));
        canvas.drawCircle(
          Offset(sx, y),
          3.2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = accentColor.withValues(alpha: 0.24),
        );
      }

      for (int p = 0; p < 2; p++) {
        final rawPos = (progress * 1.5 + i * 0.21 + p * 0.5) % 1.0;
        final headX = direction > 0
            ? rawPos * (size.width + 120) - 60
            : size.width - (rawPos * (size.width + 120) - 60);
        final tailX = headX - direction * 54.0;

        canvas.drawLine(
          Offset(tailX, y),
          Offset(headX, y),
          Paint()
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round
            ..color = accentColor.withValues(alpha: 0.36),
        );
      }
    }
  }

  // 4. Deporte: poligoni dinamici rotanti, archi di campo e vettori cinetici
  void _paintDeporte(Canvas canvas, Size size, double t) {
    final streakPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = accentColor.withValues(alpha: 0.11);

    final offset = progress * 90.0;
    for (double start = -size.height + offset;
        start < size.width + size.height;
        start += 90.0) {
      canvas.drawLine(
        Offset(start, 0),
        Offset(start - size.height * 0.55, size.height),
        streakPaint,
      );
    }

    final polyCenters = [
      Offset(size.width * 0.18, size.height * 0.30),
      Offset(size.width * 0.82, size.height * 0.65),
      Offset(size.width * 0.50, size.height * 0.50),
    ];

    for (int idx = 0; idx < polyCenters.length; idx++) {
      final center = polyCenters[idx];
      final sides = idx == 2 ? 8 : 6;
      final baseRadius = idx == 2 ? 150.0 : 88.0;
      final rot = t * (idx.isEven ? 0.6 : -0.6) + idx;

      for (int layer = 0; layer < 2; layer++) {
        final r = baseRadius + layer * 26.0;
        final path = Path();
        for (int s = 0; s <= sides; s++) {
          final angle = rot + (s * 2 * math.pi / sides);
          final pt = Offset(
            center.dx + math.cos(angle) * r,
            center.dy + math.sin(angle) * r,
          );
          if (s == 0) {
            path.moveTo(pt.dx, pt.dy);
          } else {
            path.lineTo(pt.dx, pt.dy);
          }
        }
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.15
            ..color = accentColor.withValues(alpha: 0.18 - layer * 0.05),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DynamicSectionPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.theme != theme;
  }
}
