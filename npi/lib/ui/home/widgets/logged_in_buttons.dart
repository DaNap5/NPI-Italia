import 'package:flutter/material.dart';
import 'package:npi/ui/user/widgets/user_screen.dart';

class LoggedInButtons extends StatelessWidget {
  final String username;

  const LoggedInButtons({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey,
      child: ListTile(
        leading: const Icon(Icons.account_circle),
        title: const Text('Ver mi Perfil'),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => UserPage(username: username),
            ),
          );
        },
      ),
    );
  }
}