import 'package:flutter/material.dart';

import 'package:npi/ui/friends/widgets/empty_state.dart';

class GroupsTab extends StatelessWidget {
  final List<String> groups;

  const GroupsTab({
    super.key,
    required this.groups,
  });

  @override
  Widget build(BuildContext context) {
    if (groups.isEmpty) {
      return const EmptyState(
        icon: Icons.groups_outlined,
        title: 'Todavía no perteneces a ningún grupo',
        description: 'Cuando formes parte de un grupo, aparecerá aquí.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: groups.length,
      separatorBuilder: (context, index) {
        return const Divider(height: 1);
      },
      itemBuilder: (context, index) {
        final group = groups[index];

        return ListTile(
          leading: const CircleAvatar(
            child: Icon(Icons.groups_outlined),
          ),
          title: Text(group),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Aquí podremos abrir los detalles del grupo.
          },
        );
      },
    );
  }
}