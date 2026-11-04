import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';
import 'package:npi/ui/orientation/widgets/near_view.dart';

class OrientationPage extends StatelessWidget {
  final String? username;

  const OrientationPage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orientación')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Icon(Icons.map_outlined, size: 72),
            const SizedBox(height: 24),
            Text(
              '¿Qué vista quieres explorar?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            Card(
              child: ListTile(
                leading: const Icon(Icons.layers_outlined),
                title: const Text('Vista superior de la ETSIIT'),
                subtitle: const Text('Explora las plantas del edificio'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const InsideView()),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.apartment),
                title: const Text('Vista intermedia'),
                subtitle: const Text('Vista provisional del exterior'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const NearView()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
