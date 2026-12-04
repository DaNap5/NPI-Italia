// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questa vista mostra una categoria a tutto spazio e permette di selezionarne un'altra.
import 'package:flutter/material.dart';

import 'cafeteria_category_selector.dart';

class CafeteriaCategoryView extends StatelessWidget {
  final String category;
  final List<String> categories;
  final ValueChanged<String> onCategorySelected;
  final VoidCallback onBack;

  const CafeteriaCategoryView({
    super.key,
    required this.category,
    required this.categories,
    required this.onCategorySelected,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                onPressed: onBack,
                tooltip: 'Volver a todas las categorías',
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
              Expanded(
                child: Text(
                  category,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
          CafeteriaCategorySelector(
            categories: categories,
            selectedCategory: category,
            onCategorySelected: onCategorySelected,
          ),
          const SizedBox(height: 14),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inset = constraints.maxHeight < 180 ? 12.0 : 24.0;

                return Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(inset),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.restaurant_menu,
                            color: Color(0xFFFFC45C),
                            size: 36,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            category,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'El contenido del menú se añadirá en esta sección.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
