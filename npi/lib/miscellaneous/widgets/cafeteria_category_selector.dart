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
      runSpacing: 8,
      children: [
        for (final option in categories)
          _CategoryPillButton(
            label: option,
            selected: option == selectedCategory,
            highlighted: option == highlightedCategory,
            selectedColor: selectedColor,
            onTap: () => onCategorySelected(option),
          ),
      ],
    );
  }
}

class _CategoryPillButton extends StatefulWidget {
  final String label;
  final bool selected;
  final bool highlighted;
  final Color selectedColor;
  final VoidCallback onTap;

  const _CategoryPillButton({
    required this.label,
    required this.selected,
    required this.highlighted,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  State<_CategoryPillButton> createState() => _CategoryPillButtonState();
}

class _CategoryPillButtonState extends State<_CategoryPillButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isHighlighted = _isHovered || widget.highlighted;
    final bgColor = widget.selected
        ? widget.selectedColor
        : isHighlighted
            ? Color.alphaBlend(
                widget.selectedColor.withValues(alpha: 0.22),
                const Color(0xFFF8FAFC),
              )
            : const Color(0xFFF8FAFC);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: widget.selected
                    ? const Color(0xFF0F172A)
                    : isHighlighted
                        ? widget.selectedColor
                        : const Color(0xFFCBD5E1),
                width: (widget.selected || isHighlighted) ? 1.8 : 1.2,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.selected) ...[
                  const Icon(
                    Icons.check_rounded,
                    size: 18,
                    color: Color(0xFF0F172A),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  widget.label,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
