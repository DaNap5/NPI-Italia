// Miscellanea naviga tra servizi universitari e categorie del Comedor e mostra il mock Leap Motion.
// Questo widget presenta le categorie in selettori orizzontali, senza scorrimento.
import 'package:flutter/material.dart';

class CafeteriaCategorySelector extends StatelessWidget {
  final List<String> categories;
  final String? selectedCategory;
  final String? highlightedCategory;
  final ValueChanged<String> onCategorySelected;
  final Color? accentColor;

  const CafeteriaCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    this.highlightedCategory,
    required this.onCategorySelected,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = accentColor ?? const Color(0xFFFFBE47);

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 6,
      children: [
        for (final option in categories)
          _buildCategoryChip(option, selectedColor),
      ],
    );
  }

  Widget _buildCategoryChip(String option, Color selectedColor) {
    final selected = option == selectedCategory;
    final highlighted = option == highlightedCategory;

    return ChoiceChip(
      avatar: selected
          ? const Icon(Icons.check, size: 18, color: Color(0xFF171717))
          : null,
      showCheckmark: false,
      label: Text(option),
      selected: selected,
      onSelected: (_) => onCategorySelected(option),
      selectedColor: selectedColor,
      backgroundColor: highlighted && !selected
          ? selectedColor.withValues(alpha: 0.28)
          : Colors.white,
      side: BorderSide(
        color: selected || highlighted
            ? selectedColor
            : const Color(0xFFCED3DB),
        width: selected || highlighted ? 2 : 1,
      ),
      labelStyle: const TextStyle(
        color: Color(0xFF171717),
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      labelPadding: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
