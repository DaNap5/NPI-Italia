import 'package:flutter/material.dart';

import '../view_models/groups_view_model.dart';

class CreateGroupDialog extends StatefulWidget {
  const CreateGroupDialog({
    super.key,
    required this.viewModel,
  });

  final GroupsViewModel viewModel;

  @override
  State<CreateGroupDialog> createState() =>
      _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final TextEditingController _nameController =
      TextEditingController();

  final Set<String> _selectedUsernames = {};

  GroupsViewModel get _viewModel => widget.viewModel;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  String _errorMessage(Object error) {
    if (error is ArgumentError) {
      return error.message?.toString() ??
          'Los datos introducidos no son válidos.';
    }

    if (error is StateError) {
      return error.message;
    }

    return 'No se ha podido completar la operación.';
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message)),
      );
  }

  Future<void> _createGroup() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      _showMessage('Introduce un nombre para el grupo.');
      return;
    }

    if (_selectedUsernames.isEmpty) {
      _showMessage('Selecciona al menos un amigo.');
      return;
    }

    try {
      await _viewModel.createGroup(
        name: name,
        memberUsernames: _selectedUsernames.toList(),
      );

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      _viewModel.clearError();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final isCreating = _viewModel.isCreating;

        return PopScope(
          canPop: !isCreating,
          child: AlertDialog(
            title: const Text('Crear grupo'),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: _nameController,
                      enabled: !isCreating,
                      textCapitalization:
                          TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del grupo',
                        hintText: 'Ej. Proyecto universitario',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Selecciona al menos un amigo:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ..._viewModel.friends.map((friend) {
                      final username =
                          friend['username']?.toString() ?? '';

                      final fullName =
                          friend['nombre_completo']?.toString();

                      if (username.isEmpty) {
                        return const SizedBox.shrink();
                      }

                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: _selectedUsernames.contains(
                          username,
                        ),
                        title: Text(
                          fullName?.isNotEmpty == true
                              ? fullName!
                              : username,
                        ),
                        subtitle: Text('@$username'),
                        controlAffinity:
                            ListTileControlAffinity.leading,
                        onChanged: isCreating
                            ? null
                            : (selected) {
                                setState(() {
                                  if (selected == true) {
                                    _selectedUsernames.add(
                                      username,
                                    );
                                  } else {
                                    _selectedUsernames.remove(
                                      username,
                                    );
                                  }
                                });
                              },
                      );
                    }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isCreating
                    ? null
                    : () {
                        Navigator.of(context).pop(false);
                      },
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: isCreating ? null : _createGroup,
                child: isCreating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                        ),
                      )
                    : const Text('Crear grupo'),
              ),
            ],
          ),
        );
      },
    );
  }
}