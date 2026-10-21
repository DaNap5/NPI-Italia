import 'package:flutter/material.dart';
import 'package:npi/domain/models/event.dart';

class CategoryPreferences extends StatelessWidget {
  const CategoryPreferences({
    super.key,
    required this.availableCategories,
    required this.preferredCategories,
    required this.preferencesError,
    required this.onCategorySelected,
    required this.onReorder,
  });

  final List<EventCategory> availableCategories;
  final List<EventCategory> preferredCategories;
  final bool preferencesError;

  final void Function(EventCategory category, bool selected)
      onCategorySelected;

  final void Function(int oldIndex, int newIndex) onReorder;

  // Returns the category label. DEPRECATED, ////DEPRECATED, DO NOT DELETE YET
  /*String _categoryName(EventCategory category) {
    switch (category) {
      case EventCategory.technology:
        return 'Tecnología';
      case EventCategory.sports:
        return 'Deportes';
      case EventCategory.music:
        return 'Música';
      case EventCategory.culture:
        return 'Cultura';
      case EventCategory.education:
        return 'Educación';
      case EventCategory.socialevents:
        return 'Social';
      case EventCategory.other:
        return 'Otros';
    }
  }*/

  // Returns the category label.
  String _categoryName(EventCategory category) {
    return category.label;
  }

  // Returns the category emoji. ////DEPRECATED, DO NOT DELETE YET
  /*String _categoryEmoji(EventCategory category) {
    switch (category) {
      case EventCategory.technology:
        return '💻';
      case EventCategory.sports:
        return '⚽';
      case EventCategory.music:
        return '🎵';
      case EventCategory.culture:
        return '🎨';
      case EventCategory.education:
        return '📚';
      case EventCategory.socialevents:
        return '🤝';
      case EventCategory.other:
        return '📌';
    }
  }*/

  // Returns the category emoji.
  String _categoryEmoji(EventCategory category) {
    return category.emoji;
  }

  

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Categorías de interés',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Selecciona al menos una categoría y ordénalas '
          'según tus preferencias. Puedes arrastrarlas para '
          'cambiar su prioridad.',
        ),

        const SizedBox(height: 16),

        // Available categories.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: availableCategories.map((category) {
            final selected = preferredCategories.contains(category);

            return FilterChip(
              avatar: Text(_categoryEmoji(category)),
              label: Text(_categoryName(category)),
              selected: selected,
              onSelected: (value) {
                onCategorySelected(category, value);
              },
            );
          }).toList(),
        ),

        const SizedBox(height: 16),

        // Selected categories in preference order.
        if (preferredCategories.isNotEmpty) ...[
          const Text(
            'Tu orden de preferencia',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 8),

          ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: preferredCategories.length,
            onReorder: onReorder,
            itemBuilder: (context, index) {
              final category = preferredCategories[index];

              return Card(
                key: ValueKey(category.name),
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text('${index + 1}'),
                  ),
                  title: Text(
                    '${_categoryEmoji(category)} '
                    '${_categoryName(category)}',
                  ),
                  trailing: ReorderableDragStartListener(
                    index: index,
                    child: const Icon(Icons.drag_handle),
                  ),
                ),
              );
            },
          ),
        ],

        // Validation message.
        if (preferencesError) ...[
          const SizedBox(height: 8),
          const Text(
            'Selecciona al menos una categoría de interés.',
            style: TextStyle(color: Colors.red),
          ),
        ],
      ],
    );
  }
}