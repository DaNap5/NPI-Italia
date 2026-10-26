import 'package:flutter/material.dart';

import '../../../data/repositories/friends/friends_repository.dart';
import '../../../data/repositories/groups/groups_repository.dart';
import '../view_models/groups_view_model.dart';
import 'group_card.dart';
import 'groups_empty_state.dart';
import 'group_details_page.dart';

class GroupsTab extends StatefulWidget {
  const GroupsTab({super.key});

  @override
  State<GroupsTab> createState() => _GroupsTabState();
}

class _GroupsTabState extends State<GroupsTab> {
  late final GroupsViewModel _viewModel;
  final TextEditingController _nameController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _viewModel = GroupsViewModel(
      groupsRepository: GroupsRepository(),
      friendsRepository: FriendsRepository(),
    );

    _viewModel.loadCurrentUsername();
    _viewModel.loadGroups();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _viewModel.dispose();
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

  Future<void> _showCreateGroupDialog() async {
    _nameController.clear();

    try {
      await _viewModel.loadFriends();
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      _viewModel.clearError();
      return;
    }

    if (!mounted) return;

    if (_viewModel.friends.isEmpty) {
      _showMessage(
        'Necesitas tener al menos un amigo para crear un grupo.',
      );
      return;
    }

    final selectedUsernames = <String>{};

    final created = await showDialog<bool>(
      context: context,
      barrierDismissible: !_viewModel.isCreating,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AnimatedBuilder(
              animation: _viewModel,
              builder: (context, _) {
                return AlertDialog(
                  title: const Text('Crear grupo'),
                  content: SizedBox(
                    width: 400,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _nameController,
                            enabled: !_viewModel.isCreating,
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
                                friend['username']?.toString() ??
                                '';

                            final fullName =
                                friend['nombre_completo']
                                    ?.toString();

                            if (username.isEmpty) {
                              return const SizedBox.shrink();
                            }

                            return CheckboxListTile(
                              contentPadding: EdgeInsets.zero,
                              value: selectedUsernames.contains(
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
                              onChanged: _viewModel.isCreating
                                  ? null
                                  : (selected) {
                                      setDialogState(() {
                                        if (selected == true) {
                                          selectedUsernames.add(
                                            username,
                                          );
                                        } else {
                                          selectedUsernames.remove(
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
                      onPressed: _viewModel.isCreating
                          ? null
                          : () {
                              Navigator.of(dialogContext).pop(
                                false,
                              );
                            },
                      child: const Text('Cancelar'),
                    ),
                    FilledButton(
                      onPressed: _viewModel.isCreating
                          ? null
                          : () async {
                              final name =
                                  _nameController.text.trim();

                              if (name.isEmpty) {
                                _showMessage(
                                  'Introduce un nombre para el grupo.',
                                );
                                return;
                              }

                              if (selectedUsernames.isEmpty) {
                                _showMessage(
                                  'Selecciona al menos un amigo.',
                                );
                                return;
                              }

                              try {
                                await _viewModel.createGroup(
                                  name: name,
                                  memberUsernames:
                                      selectedUsernames.toList(),
                                );

                                if (!mounted) return;

                                Navigator.of(dialogContext).pop(
                                  true,
                                );
                              } catch (error) {
                                if (!mounted) return;

                                _showMessage(
                                  _errorMessage(error),
                                );
                                _viewModel.clearError();
                              }
                            },
                      child: _viewModel.isCreating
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
                );
              },
            );
          },
        );
      },
    );

    if (!mounted) return;

    if (created == true) {
      _showMessage('Grupo creado correctamente.');
    }
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage(error),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _viewModel.loadGroups,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _viewModel.isLoading
                      ? null
                      : _showCreateGroupDialog,
                  icon: const Icon(Icons.group_add_outlined),
                  label: const Text('Crear grupo'),
                ),
              ),
            ),
            if (_viewModel.isLoading &&
                _viewModel.groups.isEmpty)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_viewModel.error != null &&
                _viewModel.groups.isEmpty)
              Expanded(
                child: _buildErrorState(_viewModel.error!),
              )
            else if (_viewModel.groups.isEmpty)
              const Expanded(
                child: GroupsEmptyState(),
              )
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _viewModel.loadGroups,
                  child: ListView.builder(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    itemCount: _viewModel.groups.length,
                    itemBuilder: (context, index) {
                      final group = _viewModel.groups[index];
                      return GroupCard(
                        name: group['name']?.toString() ?? '',
                        onTap: () async {
                          // Cargar el usuario actual si todavía no está disponible.
                          if (_viewModel.currentUsername == null) {
                            try {
                              await _viewModel.loadCurrentUsername();
                            } catch (error) {
                              if (!context.mounted) return;

                              _showMessage(_errorMessage(error));
                              return;
                            }
                          }

                          if (!context.mounted) return;

                          await Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => GroupDetailsPage(
                                group: group,
                                viewModel: _viewModel,
                              ),
                            ),
                          );

                          // Actualizar la lista al regresar.
                          if (!context.mounted) return;

                          await _viewModel.loadGroups();
                        },
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}