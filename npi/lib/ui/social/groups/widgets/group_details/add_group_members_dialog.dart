import 'package:flutter/material.dart';

class AddGroupMembersDialog extends StatefulWidget {
  const AddGroupMembersDialog({
    super.key,
    required this.friends,
  });

  final List<Map<String, dynamic>> friends;

  @override
  State<AddGroupMembersDialog> createState() =>
      _AddGroupMembersDialogState();
}

class _AddGroupMembersDialogState
    extends State<AddGroupMembersDialog> {
  final Set<String> _selectedUsernames = {};

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Añadir integrantes'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: widget.friends.map((friend) {
              final username =
                  friend['username']?.toString() ?? '';

              final fullName =
                  friend['nombre_completo']?.toString();

              return CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _selectedUsernames.contains(username),
                title: Text(
                  fullName?.isNotEmpty == true
                      ? fullName!
                      : username,
                ),
                subtitle: Text('@$username'),
                controlAffinity:
                    ListTileControlAffinity.leading,
                onChanged: (selected) {
                  setState(() {
                    if (selected == true) {
                      _selectedUsernames.add(username);
                    } else {
                      _selectedUsernames.remove(username);
                    }
                  });
                },
              );
            }).toList(),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop<List<String>?>(null);
          },
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _selectedUsernames.isEmpty
              ? null
              : () {
                  Navigator.of(context).pop<List<String>>(
                    _selectedUsernames.toList(),
                  );
                },
          child: const Text('Añadir'),
        ),
      ],
    );
  }
}