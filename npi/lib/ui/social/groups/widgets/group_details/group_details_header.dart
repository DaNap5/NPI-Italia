import 'package:flutter/material.dart';

class GroupDetailsHeader extends StatelessWidget {
  const GroupDetailsHeader({
    super.key,
    required this.name,
    required this.creator,
  });

  final String name;
  final String creator;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const CircleAvatar(
          radius: 36,
          child: Icon(
            Icons.groups_outlined,
            size: 40,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        Card(
          child: ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Creador'),
            subtitle: Text('@$creator'),
          ),
        ),
      ],
    );
  }
}