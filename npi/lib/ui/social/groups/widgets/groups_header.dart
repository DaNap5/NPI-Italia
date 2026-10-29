import 'package:flutter/material.dart';

class GroupsHeader extends StatelessWidget {
  const GroupsHeader({
    super.key,
    required this.isLoading,
    required this.onCreateGroup,
  });

  final bool isLoading;
  final VoidCallback onCreateGroup;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: isLoading ? null : onCreateGroup,
          icon: const Icon(Icons.group_add_outlined),
          label: const Text('Crear grupo'),
        ),
      ),
    );
  }
}