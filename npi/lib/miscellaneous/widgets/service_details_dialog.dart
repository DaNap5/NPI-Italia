import 'package:flutter/material.dart';

import '../models/service_option.dart';
import '../utils/open_external_url.dart';

class ServiceDetailsDialog extends StatefulWidget {
  final ServiceOption service;

  const ServiceDetailsDialog({super.key, required this.service});

  @override
  State<ServiceDetailsDialog> createState() => _ServiceDetailsDialogState();
}

class _ServiceDetailsDialogState extends State<ServiceDetailsDialog> {
  bool _isLinkHovered = false;
  bool _isCloseHovered = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF0B1426),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: widget.service.accentColor, width: 1.6),
      ),
      title: Row(
        children: [
          Image.asset(
            widget.service.imageAsset,
            width: 38,
            height: 38,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.service.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.service.description,
            style: const TextStyle(
              color: Color(0xFFF1F5F9),
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Más información:',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => setState(() => _isLinkHovered = true),
            onExit: (_) => setState(() => _isLinkHovered = false),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () =>
                  openExternalUrl(context, Uri.parse(widget.service.url)),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _isLinkHovered
                      ? const Color(0xFF172B4D)
                      : const Color(0xFF101D36),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _isLinkHovered
                        ? const Color(0xFF93C5FD)
                        : const Color(0xFF60A5FA).withValues(alpha: 0.65),
                    width: _isLinkHovered ? 1.6 : 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.open_in_new,
                      size: 18,
                      color: Color(0xFF93C5FD),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.service.url,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF93C5FD),
                          fontWeight: FontWeight.w600,
                          decoration: TextDecoration.underline,
                          decorationColor: Color(0xFF93C5FD),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isCloseHovered = true),
          onExit: (_) => setState(() => _isCloseHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            decoration: BoxDecoration(
              color: _isCloseHovered
                  ? Color.alphaBlend(
                      Colors.black.withValues(alpha: 0.14),
                      widget.service.accentColor,
                    )
                  : widget.service.accentColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Cerrar',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF08101E),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
