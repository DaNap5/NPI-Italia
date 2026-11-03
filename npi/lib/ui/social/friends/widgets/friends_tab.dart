import 'package:flutter/material.dart';

import '../../../../data/repositories/friends/friends_repository.dart';
import '../view_models/friends_view_model.dart';
import 'friend_card.dart';
import 'friends_empty_state.dart';

class FriendsTab extends StatefulWidget {
  const FriendsTab({super.key});

  @override
  State<FriendsTab> createState() => _FriendsTabState();
}

class _FriendsTabState extends State<FriendsTab> {
  late final FriendsViewModel _viewModel;
  final TextEditingController _usernameController =
      TextEditingController();

  @override
  void initState() {
    super.initState();

    _viewModel = FriendsViewModel(
      friendsRepository: FriendsRepository(),
    );

    _viewModel.loadFriends();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  String _errorMessage(Object error) {
    if (error is ArgumentError) {
      final message = error.message;
      return message?.toString() ?? error.toString();
    }

    if (error is StateError) {
      return error.message;
    }

    return error.toString().replaceFirst(
      RegExp(r'^Exception:\s*'),
      '',
    );
  }

  Future<void> _showAddFriendDialog() async {
    _usernameController.clear();

    final username = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Añadir amigo'),
          content: TextField(
            controller: _usernameController,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Nombre de usuario',
              hintText: 'Introduce el username',
            ),
            onSubmitted: (value) {
              Navigator.of(dialogContext).pop(value.trim());
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(
                  _usernameController.text.trim(),
                );
              },
              child: const Text('Añadir'),
            ),
          ],
        );
      },
    );

    if (!mounted || username == null || username.trim().isEmpty) {
      return;
    }

    try {
      await _viewModel.addFriend(username);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Amigo añadido correctamente.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage(error)),
        ),
      );
    }
  }

  Future<void> _confirmRemoveFriend(String username) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminar amigo'),
          content: Text(
            '¿Quieres eliminar a $username de tu lista de amigos?',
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
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    try {
      await _viewModel.removeFriend(username);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Amigo eliminado correctamente.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage(error)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _viewModel.isLoading
                      ? null
                      : _showAddFriendDialog,
                  icon: const Icon(Icons.person_add_outlined),
                  label: const Text('Añadir amigo'),
                ),
              ),
            ),
            if (_viewModel.isLoading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_viewModel.error != null &&
                _viewModel.friends.isEmpty)
              Expanded(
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
                          _errorMessage(_viewModel.error!),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: _viewModel.loadFriends,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_viewModel.friends.isEmpty)
              const Expanded(
                child: FriendsEmptyState(),
              )
            else
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                  ),
                  itemCount: _viewModel.friends.length,
                  itemBuilder: (context, index) {
                    final friend = _viewModel.friends[index];

                    final username =
                        friend['username'] as String? ?? '';

                    return FriendCard(
                      username: username,
                      fullName:
                          friend['nombre_completo'] as String?,
                      onRemove: () =>
                          _confirmRemoveFriend(username),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}