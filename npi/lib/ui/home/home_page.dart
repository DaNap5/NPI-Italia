import 'package:flutter/material.dart';

import 'package:npi/ui/home/view_models/home_view_model.dart';

import 'package:npi/ui/home/widgets/hello_logged_in.dart';
import 'package:npi/ui/home/widgets/hello_unregistered.dart';
import 'package:npi/ui/home/widgets/modules_button.dart';
import 'package:npi/ui/home/widgets/logged_in_buttons.dart';
import 'package:npi/ui/home/widgets/unregistered_buttons.dart';

// --------------------------------------------------
// MAIN SCREEN
// --------------------------------------------------

class HomePage extends StatefulWidget {
  final String? username;

  const HomePage({
    super.key,
    this.username,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  Future<void> _logout() async {
    final success = await _viewModel.logout();

    if (!mounted) return;

    if (success) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se ha podido cerrar la sesión'),
        ),
      );
    }
  }

  // --------------------------------------------------
  // UI BUILDING
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final username = widget.username;
    final bool isLoggedIn =
        username != null && username.isNotEmpty;

    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(''),
            actions: isLoggedIn
                ? [
                    IconButton(
                      icon: const Icon(Icons.logout),
                      tooltip: 'Cerrar sesión',
                      onPressed: _viewModel.isLoggingOut
                          ? null
                          : _logout,
                    ),
                  ]
                : [],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // FIRST COMPONENT
                if (isLoggedIn)
                  HelloLoggedIn(username: username)
                else
                  const HelloUnregistered(),

                const SizedBox(height: 32),

                ModulesButton(username: username),

                // LAST COMPONENT
                if (isLoggedIn)
                  LoggedInButtons(username: username)
                else
                  const UnregisteredButtons(),
              ],
            ),
          ),
        );
      },
    );
  }
}