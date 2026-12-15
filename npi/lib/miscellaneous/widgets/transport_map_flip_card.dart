import 'dart:math' as math;
import 'package:flutter/material.dart';

class BusStopPin {
  final String line;
  final String stopName;
  final double relX;
  final double relY;

  const BusStopPin({
    required this.line,
    required this.stopName,
    required this.relX,
    required this.relY,
  });

  factory BusStopPin.fromJson(Map<String, dynamic> json) {
    return BusStopPin(
      line: json['line'] as String? ?? '',
      stopName: json['stopName'] as String? ?? '',
      relX: (json['relX'] as num?)?.toDouble() ?? 0.5,
      relY: (json['relY'] as num?)?.toDouble() ?? 0.5,
    );
  }
}

class BusScheduleRow {
  final String line;
  final String destination;
  final String frequency;

  const BusScheduleRow({
    required this.line,
    required this.destination,
    required this.frequency,
  });

  factory BusScheduleRow.fromJson(Map<String, dynamic> json) {
    return BusScheduleRow(
      line: json['line'] as String? ?? '',
      destination: json['destination'] as String? ?? '',
      frequency: json['frequency'] as String? ?? '',
    );
  }
}

class TransportMapFlipCard extends StatefulWidget {
  final String? mapImageAsset;
  final Color accentColor;
  final List<BusStopPin> stops;
  final List<BusScheduleRow> schedules;
  final bool? showSchedule;
  final bool isHighlighted;
  final VoidCallback? onToggle;

  const TransportMapFlipCard({
    super.key,
    this.mapImageAsset,
    required this.accentColor,
    required this.stops,
    required this.schedules,
    this.showSchedule,
    this.isHighlighted = false,
    this.onToggle,
  });

  @override
  State<TransportMapFlipCard> createState() => _TransportMapFlipCardState();
}

class _TransportMapFlipCardState extends State<TransportMapFlipCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool _internalShowSchedule = false;

  bool get _isShowingSchedule => widget.showSchedule ?? _internalShowSchedule;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
      value: _isShowingSchedule ? 1.0 : 0.0,
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  void didUpdateWidget(covariant TransportMapFlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.showSchedule != null &&
        widget.showSchedule != oldWidget.showSchedule) {
      _animateTo(widget.showSchedule!);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateTo(bool showBack) {
    if (showBack) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _handleTap() {
    if (widget.onToggle != null) {
      widget.onToggle!();
      return;
    }
    setState(() => _internalShowSchedule = !_internalShowSchedule);
    _animateTo(_internalShowSchedule);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _handleTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              final angle = _animation.value * math.pi;
              final isBack = angle > math.pi / 2;

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateY(angle),
                child: isBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(math.pi),
                        child: _buildScheduleBack(context),
                      )
                    : _buildMapFront(),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildMapFront() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      decoration: BoxDecoration(
        color: const Color(0xFF0E1A30),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isHighlighted
              ? Colors.white
              : widget.accentColor.withValues(alpha: 0.75),
          width: widget.isHighlighted ? 2.6 : 1.5,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final pinWidth = (constraints.maxWidth * 0.052).clamp(24.0, 46.0);
          final pinHeight = pinWidth * 1.32;

          return Stack(
            fit: StackFit.expand,
            children: [
              if (widget.mapImageAsset != null)
                Image.asset(widget.mapImageAsset!, fit: BoxFit.cover)
              else
                const ColoredBox(
                  color: Color(0xFF10203B),
                  child: Center(
                    child: Icon(
                      Icons.map_outlined,
                      size: 64,
                      color: Color(0x33FFFFFF),
                    ),
                  ),
                ),

              // Pin responsive con punta esattamente su (relX, relY)
              for (final stop in widget.stops)
                Positioned(
                  left: (stop.relX * constraints.maxWidth - pinWidth / 2)
                      .clamp(0.0, constraints.maxWidth - pinWidth),
                  top: (stop.relY * constraints.maxHeight - pinHeight)
                      .clamp(0.0, constraints.maxHeight - pinHeight),
                  child: _StopPointerPin(
                    color: widget.accentColor,
                    width: pinWidth,
                    height: pinHeight,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildScheduleBack(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111C33),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isHighlighted ? Colors.white : widget.accentColor,
          width: widget.isHighlighted ? 2.6 : 1.5,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLargeCard = constraints.maxWidth >= 520;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Horarios de transporte',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontSize: isLargeCard ? 22 : 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Icon(
                    Icons.map_rounded,
                    size: isLargeCard ? 26 : 20,
                    color: widget.accentColor,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Expanded(
                child: ListView.separated(
                  itemCount: widget.schedules.length,
                  separatorBuilder: (_, _) => Divider(
                    color: Colors.white.withValues(alpha: 0.12),
                    height: isLargeCard ? 18 : 14,
                  ),
                  itemBuilder: (_, index) {
                    final row = widget.schedules[index];
                    return Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isLargeCard ? 12 : 9,
                            vertical: isLargeCard ? 6 : 5,
                          ),
                          decoration: BoxDecoration(
                            color: widget.accentColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            row.line,
                            style: textTheme.labelLarge?.copyWith(
                              color: const Color(0xFF08101E),
                              fontSize: isLargeCard ? 15 : 12.5,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            row.destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodyLarge?.copyWith(
                              color: Colors.white,
                              fontSize: isLargeCard ? 18 : 15.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          row.frequency,
                          style: textTheme.bodyLarge?.copyWith(
                            color: const Color(0xFFFFE082),
                            fontSize: isLargeCard ? 17.5 : 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Toca para volver al mapa',
                textAlign: TextAlign.center,
                style: textTheme.labelMedium?.copyWith(
                  color: const Color(0xFF93C5FD),
                  fontSize: isLargeCard ? 14 : 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StopPointerPin extends StatelessWidget {
  final Color color;
  final double width;
  final double height;

  const _StopPointerPin({
    required this.color,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          CustomPaint(
            size: Size(width, height),
            painter: _PinPainter(color: color),
          ),
          Padding(
            padding: EdgeInsets.only(top: width * 0.21),
            child: Icon(
              Icons.directions_bus_rounded,
              size: width * 0.50,
              color: const Color(0xFF08101E),
            ),
          ),
        ],
      ),
    );
  }
}

class _PinPainter extends CustomPainter {
  final Color color;

  const _PinPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w / 2;

    // Singolo contorno continuo a goccia (zero sovrapposizioni)
    final path = Path()
      ..moveTo(r, h)
      ..cubicTo(
        w * 0.14,
        h * 0.66,
        0,
        h * 0.48,
        0,
        r,
      )
      ..arcToPoint(
        Offset(w, r),
        radius: Radius.circular(r),
        clockwise: true,
      )
      ..cubicTo(
        w,
        h * 0.48,
        w * 0.86,
        h * 0.66,
        r,
        h,
      )
      ..close();

    canvas.drawShadow(path, Colors.black.withValues(alpha: 0.75), 4, true);

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w * 0.065).clamp(1.4, 2.4)
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _PinPainter oldDelegate) =>
      oldDelegate.color != color;
}