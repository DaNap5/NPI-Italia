import 'package:flutter/material.dart';

class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.name,
  });

  final String name;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
          child: Icon(Icons.groups_outlined),
        ),
        title: Text(name),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}