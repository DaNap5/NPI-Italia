// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo pannello mostra la vista del sensore, la gesture rilevata e la simulazione di ritorno.
import 'package:flutter/material.dart';

import '../models/gesture_snapshot.dart';

class GestureStatusPanel extends StatelessWidget {
  final GestureSnapshot snapshot;
  final VoidCallback? onMockReturnGesture;
  final double previewHeight;
  final String returnGestureLabel;
  final String returnGestureTooltip;
  final bool showPreview;

  const GestureStatusPanel({
    super.key,
    required this.snapshot,
    this.onMockReturnGesture,
    this.previewHeight = 150,
    this.returnGestureLabel = 'Simular gesto para volver',
    this.returnGestureTooltip =
        'Simular gesto Leap Motion para volver a la lista',
    this.showPreview = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showPreview)
          SizedBox(
            height: previewHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  flex: 6,
                  child: _GesturePreviewCard(
                    title: 'Vista del sensor',
                    imageAsset: 'lib/miscellaneous/assets/sensor_hand.png',
                    semanticLabel:
                        'Vista simulada de la mano en el sensor Leap Motion',
                    caption: null,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 4,
                  child: _GesturePreviewCard(
                    title: snapshot.handDetected
                        ? 'Detectado'
                        : 'Sin detección',
                    imageAsset: snapshot.handDetected
                        ? 'lib/miscellaneous/assets/detected_hand.png'
                        : null,
                    semanticLabel: snapshot.handDetected
                        ? snapshot.gestureName
                        : 'No se detecta ninguna mano',
                    caption: snapshot.handDetected ? snapshot.gestureName : null,
                  ),
                ),
              ],
            ),
          ),
        if (onMockReturnGesture != null)
          Tooltip(
            message: returnGestureTooltip,
            child: TextButton.icon(
              onPressed: onMockReturnGesture,
              icon: const Icon(Icons.swipe, size: 18),
              label: Text(returnGestureLabel),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                visualDensity: VisualDensity.compact,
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
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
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
                color: const Color(0x99081120),
                borderRadius: BorderRadius.circular(22),
              ),
              child: imageAsset == null
                  ? Center(
                      child: Icon(
                        Icons.pan_tool_outlined,
                        color: Colors.white.withValues(alpha: 0.55),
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
            const SizedBox(height: 3),
            Text(
              caption!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
