// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo widget presenta le categorie in selettori orizzontali, senza scorrimento.
import 'package:flutter/material.dart';

class CafeteriaCategorySelector extends StatelessWidget {
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CafeteriaCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 2,
      children: [
        for (final option in categories)
          ChoiceChip(
            label: Text(option),
            selected: option == selectedCategory,
            onSelected: (_) => onCategorySelected(option),
            selectedColor: const Color(0xFFFFBE47),
            backgroundColor: const Color(0xFFE6E8EB),
            side: const BorderSide(color: Color(0xFFCED3DB)),
            labelStyle: const TextStyle(
              color: Color(0xFF171717),
              fontWeight: FontWeight.w600,
            ),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
      ],
    );
  }
}
