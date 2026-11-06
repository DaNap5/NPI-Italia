import 'package:flutter/material.dart';

import '../../../../../domain/models/group.dart';
import '../../view_models/groups_view_model.dart';
import 'group_card.dart';
import 'groups_empty_state.dart';

class GroupsContent extends StatelessWidget {
  const GroupsContent({
    super.key,
    required this.viewModel,
    required this.onGroupTap,
    required this.onRetry,
    required this.errorMessage,
  });

  final GroupsViewModel viewModel;
  final ValueChanged<Group> onGroupTap;
  final VoidCallback onRetry;
  final String Function(Object error) errorMessage;

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading && viewModel.groups.isEmpty) {
      return const Expanded(
        child: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (viewModel.error != null && viewModel.groups.isEmpty) {
      return Expanded(
        child: Center(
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
                  errorMessage(viewModel.error!),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: onRetry,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (viewModel.groups.isEmpty) {
      return const Expanded(
        child: GroupsEmptyState(),
      );
    }

    return Expanded(
      child: RefreshIndicator(
        onRefresh: viewModel.loadGroups,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
          ),
          itemCount: viewModel.groups.length,
          itemBuilder: (context, index) {
            final group = viewModel.groups[index];

            return GroupCard(
              name: group.name,
              onTap: () => onGroupTap(group),
            );
          },
        ),
      ),
    );
  }
}