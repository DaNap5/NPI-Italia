import 'package:flutter/material.dart';

class FriendCard extends StatelessWidget {
  const FriendCard({
    super.key,
    required this.username,
  });

  final String username;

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
        title: Text(username),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}