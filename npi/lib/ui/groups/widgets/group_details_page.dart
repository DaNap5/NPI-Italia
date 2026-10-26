import 'package:flutter/material.dart';

import '../view_models/groups_view_model.dart';

class GroupDetailsPage extends StatefulWidget {
  const GroupDetailsPage({
    super.key,
    required this.group,
    required this.viewModel,
  });

  final Map<String, dynamic> group;
  final GroupsViewModel viewModel;

  @override
  State<GroupDetailsPage> createState() =>
      _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  bool _isAddingMembers = false;

  Map<String, dynamic> get _currentGroup {
    final groupId = widget.group['id']?.toString();

    for (final group in widget.viewModel.groups) {
      if (group['id']?.toString() == groupId) {
        return group;
      }
    }

    return widget.group;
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

  Future<void> _showAddMembersDialog() async {
    try {
      await widget.viewModel.loadFriends();
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      widget.viewModel.clearError();
      return;
    }

    if (!mounted) return;

    final currentMembers = List<String>.from(
      (_currentGroup['members'] as List? ?? [])
          .whereType<String>(),
    );

    bool isAlreadyMember(String username) {
      return currentMembers.any(
        (member) =>
            member.trim().toLowerCase() ==
            username.trim().toLowerCase(),
      );
    }

    final availableFriends = widget.viewModel.friends
        .where((friend) {
          final username = friend['username']?.toString() ?? '';

          return username.isNotEmpty &&
              !isAlreadyMember(username);
        })
        .toList();

    if (availableFriends.isEmpty) {
      _showMessage(
        'No tienes amigos nuevos que añadir a este grupo.',
      );
      return;
    }

    final selectedUsernames = <String>{};

    final selected = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Añadir integrantes'),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: availableFriends.map((friend) {
                      final username =
                          friend['username']?.toString() ?? '';

                      final fullName =
                          friend['nombre_completo']?.toString();

                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: selectedUsernames.contains(username),
                        title: Text(
                          fullName?.isNotEmpty == true
                              ? fullName!
                              : username,
                        ),
                        subtitle: Text('@$username'),
                        controlAffinity:
                            ListTileControlAffinity.leading,
                        onChanged: (value) {
                          setDialogState(() {
                            if (value == true) {
                              selectedUsernames.add(username);
                            } else {
                              selectedUsernames.remove(username);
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
                    Navigator.of(dialogContext).pop(false);
                  },
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: selectedUsernames.isEmpty
                      ? null
                      : () {
                          Navigator.of(dialogContext).pop(true);
                        },
                  child: const Text('Añadir'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || selected != true) return;

    final groupId = _currentGroup['id']?.toString();

    if (groupId == null || groupId.isEmpty) {
      _showMessage('No se ha podido identificar el grupo.');
      return;
    }

    setState(() {
      _isAddingMembers = true;
    });

    try {
      await widget.viewModel.addMembers(
        groupId: groupId,
        memberUsernames: selectedUsernames.toList(),
      );

      if (!mounted) return;

      _showMessage('Integrantes añadidos correctamente.');
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      widget.viewModel.clearError();
    } finally {
      if (mounted) {
        setState(() {
          _isAddingMembers = false;
        });
      }
    }
  }

  Future<void> _confirmGroupAction({required bool delete}) async {
    final action = delete ? 'eliminar' : 'abandonar';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(delete ? 'Eliminar grupo' : 'Salir del grupo'),
        content: Text(
          delete
              ? '¿Seguro que quieres eliminar este grupo? '
                  'Esta acción no se puede deshacer.'
              : '¿Seguro que quieres abandonar este grupo? '
                  'Si eres el creador, el grupo se eliminará.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(delete ? 'Eliminar' : 'Salir'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    final groupId = _currentGroup['id']?.toString();

    if (groupId == null || groupId.isEmpty) {
      _showMessage('No se ha podido identificar el grupo.');
      return;
    }

    try {
      if (delete) {
        await widget.viewModel.deleteGroup(groupId);
      } else {
        await widget.viewModel.leaveGroup(groupId);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            delete
                ? 'Grupo eliminado correctamente.'
                : 'Has salido del grupo correctamente.',
          ),
        ),
      );

      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      widget.viewModel.clearError();
    }
  }

  bool get _isCreator {
    final creator = _currentGroup['creator']?.toString() ?? '';
    final username = widget.viewModel.currentUsername ?? '';

    return creator.trim().toLowerCase() ==
        username.trim().toLowerCase();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final group = _currentGroup;

        final name = group['name']?.toString() ?? '';
        final creator = group['creator']?.toString() ?? '';
        final members = List<String>.from(
          (group['members'] as List? ?? [])
              .whereType<String>(),
        );

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalles del grupo'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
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
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall,
              ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Creador'),
                  subtitle: Text('@$creator'),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Integrantes (${members.length})',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium,
                  ),
                  TextButton.icon(
                    onPressed: _isAddingMembers
                        ? null
                        : _showAddMembersDialog,
                    icon: _isAddingMembers
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.person_add_outlined),
                    label: Text(
                      _isAddingMembers ? 'Añadiendo...' : 'Añadir',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (members.isEmpty)
                const Text('Este grupo no tiene integrantes.')
              else
                ...members.map(
                  (username) => Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Text(
                          username.isNotEmpty
                              ? username[0].toUpperCase()
                              : '?',
                        ),
                      ),
                      title: Text('@$username'),
                      subtitle: username.trim().toLowerCase() ==
                              creator.trim().toLowerCase()
                          ? const Text('Creador del grupo')
                          : null,
                    ),
                  ),
                ),
              
              const SizedBox(height: 24),

              OutlinedButton.icon(
                onPressed: () => _confirmGroupAction(delete: false),
                icon: const Icon(Icons.exit_to_app),
                label: const Text('Salir del grupo'),
              ),

              if (_isCreator) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _confirmGroupAction(delete: true),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Eliminar grupo'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}