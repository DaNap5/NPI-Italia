import 'package:flutter/material.dart';

import '../models/service_section_category.dart';
import '../utils/open_external_url.dart';
import 'glass_card.dart';

class CafeteriaCategoryView extends StatelessWidget {
  final ServiceSectionCategory category;
  final Color accentColor;
  final bool compact;

  const CafeteriaCategoryView({
    super.key,
    required this.category,
    required this.accentColor,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 30,
      blurSigma: 16,
      tintColor: const Color(0xFF08101E),
      tintAlpha: 0.82,
      padding: EdgeInsets.all(compact ? 14 : 22),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final iconSize = constraints.maxHeight < 180 ? 28.0 : 40.0;

          return Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: SizedBox(
                width: constraints.maxWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(category.icon, size: iconSize, color: accentColor),
                    SizedBox(height: compact ? 5 : 10),
                    Text(
                      category.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: compact ? 20 : 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: compact ? 6 : 10),
                    Text(
                      category.description,
                      textAlign: TextAlign.center,
                      maxLines: compact ? 4 : 5,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: const Color(0xFFF1F5F9),
                        fontSize: compact ? 13 : 15.5,
                        height: 1.45,
                      ),
                    ),
                    if (category.isQrResource) ...[
                      SizedBox(height: compact ? 6 : 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.qr_code_2,
                              size: compact ? 18 : 22,
                              color: accentColor,
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Recurso público, sin inicio de sesión',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (category.url != null) ...[
                      SizedBox(height: compact ? 8 : 14),
                      _OfficialActionPill(
                        label: category.actionLabel,
                        accentColor: accentColor,
                        onPressed: () => openExternalUrl(
                          context,
                          Uri.parse(category.url!),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OfficialActionPill extends StatefulWidget {
  final String label;
  final Color accentColor;
  final VoidCallback onPressed;

  const _OfficialActionPill({
    required this.label,
    required this.accentColor,
    required this.onPressed,
  });

  @override
  State<_OfficialActionPill> createState() => _OfficialActionPillState();
}

class _OfficialActionPillState extends State<_OfficialActionPill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final fillColor = _isHovered
        ? Color.alphaBlend(
            Colors.black.withValues(alpha: 0.12),
            widget.accentColor,
          )
        : widget.accentColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: FilledButton.icon(
        onPressed: widget.onPressed,
        icon: const Icon(Icons.open_in_new, size: 18),
        label: Text(
          widget.label,
          style: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 14,
          ),
        ),
        style: FilledButton.styleFrom(
          backgroundColor: fillColor,
          foregroundColor: const Color(0xFF08101E),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          side: _isHovered
              ? const BorderSide(color: Color(0xFF08101E), width: 1.5)
              : BorderSide.none,
        ),
      ),
    );
  }
}
