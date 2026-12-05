import 'package:flutter/material.dart';

import '../models/gesture_snapshot.dart';

class GestureStatusPanel extends StatefulWidget {
  final GestureSnapshot snapshot;
  final VoidCallback? onMockReturnGesture;
  final double previewHeight;
  final bool showPreview;
  final String returnGestureLabel;
  final String returnGestureTooltip;

  const GestureStatusPanel({
    super.key,
    required this.snapshot,
    this.onMockReturnGesture,
    this.previewHeight = 150,
    this.showPreview = true,
    this.returnGestureLabel = 'Simular gesto para volver',
    this.returnGestureTooltip =
        'Simular gesto Leap Motion para volver a la lista',
  });

  @override
  State<GestureStatusPanel> createState() => _GestureStatusPanelState();
}

class _GestureStatusPanelState extends State<GestureStatusPanel> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showPreview)
          SizedBox(
            height: widget.previewHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Expanded(
                  flex: 6,
                  child: _GesturePreviewCard(
                    title: 'Vista del sensor',
                    imageAsset: 'lib/miscellaneous/assets/sensor_hand.png',
                    semanticLabel:
                        'Vista de la mano en el sensor Leap Motion',
                    caption: null,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
                  child: _GesturePreviewCard(
                    title: widget.snapshot.handDetected
                        ? 'Detectado'
                        : 'Sin detección',
                    imageAsset: widget.snapshot.handDetected
                        ? 'lib/miscellaneous/assets/detected_hand.png'
                        : null,
                    semanticLabel: widget.snapshot.handDetected
                        ? widget.snapshot.gestureName
                        : 'No se detecta ninguna mano',
                    caption: widget.snapshot.handDetected
                        ? widget.snapshot.gestureName
                        : null,
                  ),
                ),
              ],
            ),
          ),
        if (widget.onMockReturnGesture != null)
          Tooltip(
            message: widget.returnGestureTooltip,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _isHovered = true),
              onExit: (_) => setState(() => _isHovered = false),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: BoxDecoration(
                  color: _isHovered
                      ? const Color(0xCC16233B)
                      : const Color(0x9908101E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _isHovered
                        ? Colors.white.withValues(alpha: 0.60)
                        : Colors.white.withValues(alpha: 0.28),
                    width: 1.2,
                  ),
                ),
                child: TextButton.icon(
                  onPressed: widget.onMockReturnGesture,
                  icon: const Icon(Icons.swipe, size: 18),
                  label: Text(
                    widget.returnGestureLabel,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _GesturePreviewCard extends StatelessWidget {
  final String title;
  final String? imageAsset;
  final String semanticLabel;
  final String? caption;

  const _GesturePreviewCard({
    required this.title,
    required this.imageAsset,
    required this.semanticLabel,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      decoration: BoxDecoration(
        color: const Color(0xCC081120),
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.35,
            ),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xE6050B16),
                borderRadius: BorderRadius.circular(22),
              ),
              child: imageAsset == null
                  ? Center(
                      child: Icon(
                        Icons.pan_tool_outlined,
                        color: Colors.white.withValues(alpha: 0.72),
                        size: 42,
                        semanticLabel: semanticLabel,
                      ),
                    )
                  : Image.asset(
                      imageAsset!,
                      fit: BoxFit.contain,
                      semanticLabel: semanticLabel,
                    ),
            ),
          ),
          if (caption != null) ...[
            const SizedBox(height: 4),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
