import 'package:flutter/material.dart';

import '../../view_models/groups_view_model.dart';
import 'add_group_members_dialog.dart';
import 'group_actions_section.dart';
import 'group_details_header.dart';
import 'group_members_section.dart';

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

  GroupsViewModel get _viewModel => widget.viewModel;

  Map<String, dynamic> get _currentGroup {
    final groupId = widget.group['id']?.toString();

    for (final group in _viewModel.groups) {
      if (group['id']?.toString() == groupId) {
        return group;
      }
    }

    return widget.group;
  }

  bool get _isCreator {
    final creator = _currentGroup['creator']?.toString() ?? '';
    final username = _viewModel.currentUsername ?? '';

    return creator.trim() ==
        username.trim();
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
      await _viewModel.loadFriends();
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      _viewModel.clearError();
      return;
    }

    if (!mounted) return;

    final currentMembers = List<String>.from(
      (_currentGroup['members'] as List? ?? [])
          .whereType<String>(),
    );

    final normalizedMembers = currentMembers
        .map((member) => member.trim())
        .toSet();

    final availableFriends = _viewModel.friends.where((friend) {
      final username = friend['username']?.toString() ?? '';

      return username.isNotEmpty &&
          !normalizedMembers.contains(
            username.trim(),
          );
    }).toList();

    if (availableFriends.isEmpty) {
      _showMessage(
        'No tienes amigos nuevos que añadir a este grupo.',
      );
      return;
    }

    final selectedUsernames = await showDialog<List<String>>(
      context: context,
      builder: (context) {
        return AddGroupMembersDialog(
          friends: availableFriends,
        );
      },
    );

    if (!mounted ||
        selectedUsernames == null ||
        selectedUsernames.isEmpty) {
      return;
    }

    final groupId = _currentGroup['id']?.toString();

    if (groupId == null || groupId.isEmpty) {
      _showMessage('No se ha podido identificar el grupo.');
      return;
    }

    setState(() {
      _isAddingMembers = true;
    });

    try {
      await _viewModel.addMembers(
        groupId: groupId,
        memberUsernames: selectedUsernames,
      );

      if (!mounted) return;

      _showMessage('Integrantes añadidos correctamente.');
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
      _viewModel.clearError();
    } finally {
      if (mounted) {
        setState(() {
          _isAddingMembers = false;
        });
      }
    }
  }

  Future<void> _confirmGroupAction({
    required bool delete,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          delete ? 'Eliminar grupo' : 'Salir del grupo',
        ),
        content: Text(
          delete
              ? '¿Seguro que quieres eliminar este grupo? '
                  'Esta acción no se puede deshacer.'
              : '¿Seguro que quieres abandonar este grupo? '
                  'Si eres el creador, el grupo se eliminará.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(false);
            },
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop(true);
            },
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
        await _viewModel.deleteGroup(groupId);
      } else {
        await _viewModel.leaveGroup(groupId);
      }

      if (!mounted) return;

      _showMessage(
        delete
            ? 'Grupo eliminado correctamente.'
            : 'Has salido del grupo correctamente.',
      );

      Navigator.of(context).pop();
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
              GroupDetailsHeader(
                name: name,
                creator: creator,
              ),
              const SizedBox(height: 16),
              GroupMembersSection(
                members: members,
                creator: creator,
                isAddingMembers: _isAddingMembers,
                onAddMembers: _showAddMembersDialog,
              ),
              const SizedBox(height: 24),
              GroupActionsSection(
                isCreator: _isCreator,
                onLeaveGroup: () {
                  _confirmGroupAction(delete: false);
                },
                onDeleteGroup: () {
                  _confirmGroupAction(delete: true);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}