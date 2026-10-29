import 'package:flutter/material.dart';

import '../../../data/repositories/friends/friends_repository.dart';
import '../../../data/repositories/groups/groups_repository.dart';
import '../view_models/groups_view_model.dart';
import 'create_group_dialog.dart';
import 'group_card.dart';
import 'group_details_page.dart';
import 'groups_empty_state.dart';

class GroupsTab extends StatefulWidget {
  const GroupsTab({super.key});

  @override
  State<GroupsTab> createState() => _GroupsTabState();
}

class _GroupsTabState extends State<GroupsTab> {
  late final GroupsViewModel _viewModel;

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

    final created = await showDialog<bool>(
      context: context,
      builder: (context) {
        return CreateGroupDialog(
          viewModel: _viewModel,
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

  Future<void> _openGroup(
    Map<String, dynamic> group,
  ) async {
    if (_viewModel.currentUsername == null) {
      try {
        await _viewModel.loadCurrentUsername();
      } catch (error) {
        if (!mounted) return;

        _showMessage(_errorMessage(error));
        return;
      }
    }

    if (!mounted) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => GroupDetailsPage(
          group: group,
          viewModel: _viewModel,
        ),
      ),
    );

    if (!mounted) return;

    await _viewModel.loadGroups();
  }

  Widget _buildGroupsList() {
    return RefreshIndicator(
      onRefresh: _viewModel.loadGroups,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
        ),
        itemCount: _viewModel.groups.length,
        itemBuilder: (context, index) {
          final group = _viewModel.groups[index];

          return GroupCard(
            name: group['name']?.toString() ?? '',
            onTap: () => _openGroup(group),
          );
        },
      ),
    );
  }

  Widget _buildContent() {
    if (_viewModel.isLoading &&
        _viewModel.groups.isEmpty) {
      return const Expanded(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_viewModel.error != null &&
        _viewModel.groups.isEmpty) {
      return Expanded(
        child: _buildErrorState(_viewModel.error!),
      );
    }

    if (_viewModel.groups.isEmpty) {
      return const Expanded(
        child: GroupsEmptyState(),
      );
    }

    return Expanded(
      child: _buildGroupsList(),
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
                  icon: const Icon(
                    Icons.group_add_outlined,
                  ),
                  label: const Text('Crear grupo'),
                ),
              ),
            ),
            _buildContent(),
          ],
        );
      },
    );
  }
}