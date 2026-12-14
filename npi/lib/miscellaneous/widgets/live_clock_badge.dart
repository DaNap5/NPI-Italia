import 'dart:async';

import 'package:flutter/material.dart';

class LiveClockBadge extends StatefulWidget {
  const LiveClockBadge({super.key});

  @override
  State<LiveClockBadge> createState() => _LiveClockBadgeState();
}

class _LiveClockBadgeState extends State<LiveClockBadge> {
  late DateTime _now;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final isPortrait = MediaQuery.sizeOf(context).height > MediaQuery.sizeOf(context).width;
    final timeStr = '${_two(_now.hour)}:${_two(_now.minute)}:${_two(_now.second)}';
    final dateStr = '${_two(_now.day)}/${_two(_now.month)}/${_now.year}';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isPortrait ? 20 : 16,
        vertical: isPortrait ? 12 : 9,
      ),
      decoration: BoxDecoration(
        color: const Color(0xCC0A1324),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.28),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.access_time_rounded,
            color: const Color(0xFFFFC45C),
            size: isPortrait ? 26 : 21,
          ),
          SizedBox(width: isPortrait ? 10 : 8),
          Text(
            timeStr,
            style: TextStyle(
              color: Colors.white,
              fontSize: isPortrait ? 23 : 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          SizedBox(width: isPortrait ? 12 : 10),
          Container(
            width: 1.5,
            height: isPortrait ? 20 : 16,
            color: Colors.white.withValues(alpha: 0.28),
          ),
          SizedBox(width: isPortrait ? 12 : 10),
          Text(
            dateStr,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: isPortrait ? 19 : 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
