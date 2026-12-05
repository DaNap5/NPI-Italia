import 'package:flutter/material.dart';

import '../models/service_option.dart';
import 'glass_card.dart';

class ServiceCard extends StatefulWidget {
  final ServiceOption service;
  final VoidCallback onTap;
  final bool isHighlighted;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    this.isHighlighted = false,
  });

  @override
  State<ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<ServiceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isSelected = _isHovered || widget.isHighlighted;
    final accent = widget.service.accentColor;
    final borderRadius = BorderRadius.circular(27);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.24),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: GlassCard(
          borderRadius: 27,
          blurSigma: 14,
          tintColor: const Color(0xFF08101E),
          tintAlpha: isSelected ? 0.72 : 0.80,
          padding: EdgeInsets.zero,
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            child: InkWell(
              borderRadius: borderRadius,
              splashColor: accent.withValues(alpha: 0.22),
              highlightColor: accent.withValues(alpha: 0.14),
              onTap: widget.onTap,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isSelected
                        ? [
                            accent.withValues(alpha: 0.36),
                            accent.withValues(alpha: 0.18),
                          ]
                        : [
                            accent.withValues(alpha: 0.26),
                            accent.withValues(alpha: 0.11),
                          ],
                  ),
                  border: Border.all(
                    color: isSelected
                        ? accent
                        : accent.withValues(alpha: 0.65),
                    width: isSelected ? 2.0 : 1.3,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Image.asset(
                          widget.service.imageAsset,
                          fit: BoxFit.contain,
                          semanticLabel: widget.service.title,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.service.title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
