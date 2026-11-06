import 'package:flutter/material.dart';

class GroupActionsSection extends StatelessWidget {
  const GroupActionsSection({
    super.key,
    required this.isCreator,
    required this.onLeaveGroup,
    required this.onDeleteGroup,
  });

  final bool isCreator;
  final VoidCallback onLeaveGroup;
  final VoidCallback onDeleteGroup;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        OutlinedButton.icon(
          onPressed: onLeaveGroup,
          icon: const Icon(Icons.exit_to_app),
          label: const Text('Salir del grupo'),
        ),
        if (isCreator) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onDeleteGroup,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Eliminar grupo'),
            style: OutlinedButton.styleFrom(
              foregroundColor:
                  Theme.of(context).colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}