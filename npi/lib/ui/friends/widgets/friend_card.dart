import 'package:flutter/material.dart';

class FriendCard extends StatelessWidget {
  const FriendCard({
    super.key,
    required this.username,
    this.fullName,
    required this.onRemove,
  });

  final String username;
  final String? fullName;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            username.isNotEmpty
                ? username[0].toUpperCase()
                : '?',
          ),
        ),
        title: Text(
          fullName?.isNotEmpty == true ? fullName! : username,
        ),
        subtitle: Text('@$username'),
        trailing: IconButton(
          tooltip: 'Eliminar amigo',
          icon: const Icon(Icons.person_remove_outlined),
          onPressed: onRemove,
        ),
      ),
    );
  }
}