import 'package:flutter/material.dart';

import '../../../../domain/models/group.dart';
import '../../../../data/repositories/friends/friends_repository.dart';
import '../../../../data/repositories/groups/groups_repository.dart';
import '../view_models/groups_view_model.dart';
import 'create_group_dialog.dart';
import 'groups_header.dart';
import 'group_details/group_details_page.dart';
import 'groups_content/groups_content.dart';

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

  Future<void> _openGroup(Group group) async {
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        return Column(
          children: [
            GroupsHeader(
              isLoading: _viewModel.isLoading,
              onCreateGroup: _showCreateGroupDialog,
            ),
            GroupsContent(
              viewModel: _viewModel,
              onGroupTap: _openGroup,
              onRetry: _viewModel.loadGroups,
              errorMessage: _errorMessage,
            ),
          ],
        );
      },
    );
  }
}