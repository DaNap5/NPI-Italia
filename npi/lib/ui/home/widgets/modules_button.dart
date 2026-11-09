import 'package:flutter/material.dart';

import 'package:npi/ui/calendar/widgets/calendar_screen.dart';
import 'package:npi/ui/events/widgets/event_screen.dart';
import 'package:npi/ui/orientation/orientation_page.dart';
import 'package:npi/ui/orientation/widgets/orientation_screen.dart';
import 'package:npi/ui/miscellaneous/widgets/miscellaneous_page.dart';
import 'package:npi/ui/orientation/directions_page.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

class ModulesButton extends StatelessWidget {
  final String? username;

  const ModulesButton({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    final bool isLoggedIn = username != null && username!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Schedules.
        if (isLoggedIn) ...[
          Card(
            color: Colors.red,
            child: ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: const Text('Horarios'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => CalendarScreen()),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
        // Events.
        Card(
          color: Colors.green,
          child: ListTile(
            leading: const Icon(Icons.diversity_1),
            title: const Text('Eventos'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => EventsMainPage(username: username),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Faculty exploration.
        Card(
          color: Colors.blue,
          child: ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('Explorar facultad'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const InsideView()),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        Card(
          color: Colors.blue,
          child: ListTile(
            leading: const Icon(Icons.directions_outlined),
            title: const Text('Llévame a algún sitio'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const DirectionsPage()),
              );
            },
          ),
        ),

        const SizedBox(height: 128),

        const SizedBox(height: 12),

        // Miscellaneous.
        Card(
          color: Colors.yellow,
          child: ListTile(
            leading: const Icon(Icons.map_outlined),
            title: const Text('No encuentro lo que quiero hacer'),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MiscellaneousPage(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
