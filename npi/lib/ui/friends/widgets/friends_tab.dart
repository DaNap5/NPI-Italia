import 'package:flutter/material.dart';

import 'package:npi/ui/friends/widgets/empty_state.dart';

class FriendsTab extends StatelessWidget {
  final List<String> friends;

  const FriendsTab({
    super.key,
    required this.friends,
  });

  @override
  Widget build(BuildContext context) {
    if (friends.isEmpty) {
      return const EmptyState(
        icon: Icons.people_outline,
        title: 'Todavía no tienes amigos',
        description: 'Cuando añadas amigos, aparecerán aquí.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: friends.length,
      separatorBuilder: (context, index) {
        return const Divider(height: 1);
      },
      itemBuilder: (context, index) {
        final friend = friends[index];

        return ListTile(
          leading: CircleAvatar(
            child: Text(
              friend.isNotEmpty ? friend[0].toUpperCase() : '?',
            ),
          ),
          title: Text(friend),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            // Aquí podremos abrir el perfil del amigo.
          },
        );
      },
    );
  }
}