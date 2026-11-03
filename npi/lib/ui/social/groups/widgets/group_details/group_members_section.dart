import 'package:flutter/material.dart';

class GroupMembersSection extends StatelessWidget {
  const GroupMembersSection({
    super.key,
    required this.members,
    required this.creator,
    required this.isAddingMembers,
    required this.onAddMembers,
  });

  final List<String> members;
  final String creator;
  final bool isAddingMembers;
  final VoidCallback? onAddMembers;

  @override
  Widget build(BuildContext context) {
    final normalizedCreator = creator.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Integrantes (${members.length})',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (onAddMembers != null)
            TextButton.icon(
              onPressed: isAddingMembers ? null : onAddMembers,
              icon: isAddingMembers
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.person_add_outlined),
              label: Text(
                isAddingMembers ? 'Añadiendo...' : 'Añadir',
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (members.isEmpty)
          const Text('Este grupo no tiene integrantes.')
        else
          ...members.map((username) {
            final isCreator =
                username.trim() ==
                    normalizedCreator;

            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(
                    username.isNotEmpty
                        ? username[0]
                        : '?',
                  ),
                ),
                title: Text('@$username'),
                subtitle: isCreator
                    ? const Text('Creador del grupo')
                    : null,
              ),
            );
          }),
      ],
    );
  }
}