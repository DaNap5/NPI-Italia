import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/widgets/inside_view.dart';

class NearView extends StatelessWidget {
  const NearView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vista intermedia')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.asset(
                  'assets/orientation/Etsii.jpg',
                  fit: BoxFit.contain,
                  semanticLabel: 'Exterior de la ETSIIT',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Vista provisional: esta pantalla se sustituirá por el mapa del entorno de la ETSIIT',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const InsideView()),
                ),
                icon: const Icon(Icons.layers_outlined),
                label: const Text('Ver mapa ETSIIT'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
