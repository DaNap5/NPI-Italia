import 'package:flutter/material.dart';

class CafeteriaCategorySelector extends StatelessWidget {
  final List<String> categories;
  final String? selectedCategory;
  final String? highlightedCategory;
  final ValueChanged<String> onCategorySelected;
  final Color? accentColor;
  final List<GlobalKey>? itemKeys;

  const CafeteriaCategorySelector({
    super.key,
    required this.categories,
    required this.selectedCategory,
    this.highlightedCategory,
    required this.onCategorySelected,
    this.accentColor,
    this.itemKeys,
  });

  @override
  Widget build(BuildContext context) {
    final selectedColor = accentColor ?? const Color(0xFFFFBE47);
    final isPortrait =
        MediaQuery.sizeOf(context).height > MediaQuery.sizeOf(context).width;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: isPortrait ? 12 : 10,
      runSpacing: isPortrait ? 10 : 8,
      children: [
        for (var i = 0; i < categories.length; i++)
          _CategoryPillButton(
            key: itemKeys != null && i < itemKeys!.length ? itemKeys![i] : null,
            label: categories[i],
            selected: categories[i] == selectedCategory,
            highlighted: categories[i] == highlightedCategory,
            selectedColor: selectedColor,
            isPortrait: isPortrait,
            onTap: () => onCategorySelected(categories[i]),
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
  final bool isPortrait;
  final VoidCallback onTap;

  const _CategoryPillButton({
    super.key,
    required this.label,
    required this.selected,
    required this.highlighted,
    required this.selectedColor,
    required this.isPortrait,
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
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: EdgeInsets.symmetric(
              horizontal: widget.isPortrait ? 22 : 18,
              vertical: widget.isPortrait ? 15 : 12,
            ),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: widget.selected
                    ? const Color(0xFF0F172A)
                    : isHighlighted
                    ? widget.selectedColor
                    : const Color(0xFFCBD5E1),
                width: (widget.selected || isHighlighted) ? 2.0 : 1.3,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.selected) ...[
                  Icon(
                    Icons.check_rounded,
                    size: widget.isPortrait ? 22 : 19,
                    color: const Color(0xFF0F172A),
                  ),
                  const SizedBox(width: 7),
                ],
                Text(
                  widget.label,
                  style: TextStyle(
                    color: const Color(0xFF0F172A),
                    fontSize: widget.isPortrait ? 20.5 : 18.5,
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

