// Miscellanea mostra una scheda informativa a pagine fisse per ogni categoria.
// Il widget mantiene il contenuto e la navigazione interna nella card centrale.
import 'package:flutter/material.dart';

import '../models/service_section_category.dart';
import '../utils/open_external_url.dart';
import 'glass_card.dart';

class CafeteriaCategoryView extends StatelessWidget {
  static const itemsPerPage = 2;

  final ServiceSectionCategory category;
  final Color accentColor;
  final bool compact;
  final int pageIndex;
  final ValueChanged<int> onPageChanged;

  const CafeteriaCategoryView({
    super.key,
    required this.category,
    required this.accentColor,
    required this.compact,
    required this.pageIndex,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = category.contentItems;
    final pageCount = (items.length / itemsPerPage).ceil();
    final currentPage = pageIndex.clamp(0, pageCount - 1);
    final pageItems = items
        .skip(currentPage * itemsPerPage)
        .take(itemsPerPage)
        .toList(growable: false);

    return GlassCard(
      borderRadius: 30,
      blurSigma: 16,
      tintColor: const Color(0xFF0D1526),
      tintAlpha: 0.58,
      padding: EdgeInsets.all(compact ? 14 : 22),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        children: [
          Icon(
            category.icon,
            size: compact ? 30 : 40,
            color: accentColor,
          ),
          SizedBox(height: compact ? 4 : 8),
          Text(
            category.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 19 : 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final item in pageItems)
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: compact ? 4 : 8,
                        horizontal: compact ? 4 : 12,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Icon(
                              Icons.circle,
                              size: compact ? 7 : 9,
                              color: accentColor,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item,
                              textAlign: TextAlign.left,
                              maxLines: compact ? 3 : 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: compact ? 12 : 15,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (pageCount > 1)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Página anterior',
                  onPressed: () => onPageChanged(
                    (currentPage - 1 + pageCount) % pageCount,
                  ),
                  icon: const Icon(Icons.chevron_left),
                  color: accentColor,
                ),
                Text(
                  '${currentPage + 1} / $pageCount',
                  key: const ValueKey('category-page-indicator'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                IconButton(
                  tooltip: 'Página siguiente',
                  onPressed: () =>
                      onPageChanged((currentPage + 1) % pageCount),
                  icon: const Icon(Icons.chevron_right),
                  color: accentColor,
                ),
              ],
            ),
          if (category.isQrResource)
            Padding(
              padding: EdgeInsets.only(bottom: compact ? 2 : 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.qr_code_2,
                    size: compact ? 18 : 22,
                    color: accentColor,
                  ),
                  const SizedBox(width: 6),
                  const Flexible(
                    child: Text(
                      'Recurso público, sin inicio de sesión',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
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
    );
  }
}
