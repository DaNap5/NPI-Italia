// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questa vista mostra il contenuto della categoria attiva condiviso dalle sezioni.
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
      tintColor: const Color(0xFF0D1526),
      tintAlpha: 0.58,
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
                        fontSize: compact ? 19 : 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: compact ? 5 : 10),
                    Text(
                      category.description,
                      textAlign: TextAlign.center,
                      maxLines: compact ? 4 : 5,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: compact ? 12 : 15,
                        height: 1.4,
                      ),
                    ),
                    if (category.isQrResource) ...[
                      SizedBox(height: compact ? 4 : 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 6,
                        children: [
                          Icon(
                            Icons.qr_code_2,
                            size: compact ? 20 : 24,
                            color: accentColor,
                          ),
                          const Text(
                            'Recurso público, sin inicio de sesión',
                            textAlign: TextAlign.center,
                            style:
                                TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                    if (category.url != null)
                      TextButton.icon(
                        onPressed: () => openExternalUrl(
                          context,
                          Uri.parse(category.url!),
                        ),
                        icon: const Icon(Icons.open_in_new, size: 17),
                        label: Text(category.actionLabel),
                        style: TextButton.styleFrom(
                          foregroundColor: accentColor,
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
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
