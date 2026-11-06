import 'package:flutter/material.dart';

import 'package:npi/ui/calendar/widgets/calendar_screen.dart';
import 'package:npi/ui/user/widgets/user_screen.dart';
import 'package:npi/ui/social/widgets/friends_group_page.dart';

class LoggedInButtons extends StatelessWidget {
  final String username;

  const LoggedInButtons({
    super.key,
    required this.username,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          color: Colors.indigo.shade100,
          child: ListTile(
            leading: const Icon(Icons.calendar_month),
            title: const Text('Ver mi calendario'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CalendarScreen(),
                ),
              );
            },
          ),
        ),

        // --------------------------------------------------
        // PROFILE BUTTON
        // --------------------------------------------------

        Card(
          color: Colors.grey,
          child: ListTile(
            leading: const Icon(Icons.account_circle),
            title: const Text('Ver mi Perfil'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UserPage(
                    username: username,
                  ),
                ),
              );
            },
          ),
        ),

        // --------------------------------------------------
        // FRIENDS AND GROUPS BUTTON
        // --------------------------------------------------

        Card(
          color: Colors.grey,
          child: ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Mis amigos / Mis grupos'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FriendsGroupPage(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
