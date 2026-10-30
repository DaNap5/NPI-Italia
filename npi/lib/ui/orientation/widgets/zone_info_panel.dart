import 'package:flutter/material.dart';
import 'package:npi/ui/orientation/models/map_zone.dart';

class ZoneInfoPanel extends StatelessWidget {
  const ZoneInfoPanel({super.key, required this.zone, required this.onClose});
  final MapZone zone;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('zone-info-panel'),
    elevation: 8,
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(16),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 16, right: 4, top: 4),
          child: Row(
            children: [
              Icon(Icons.local_library_outlined, color: zone.color),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  zone.name,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: onClose,
                tooltip: 'Cerrar información',
                icon: const Icon(Icons.close),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        const Expanded(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Planta: Primera',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 12),
                Text(
                  'Información provisional',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Esta ficha sirve para probar la consulta de información de la Biblioteca. '
                  'La descripción y las imágenes definitivas se incorporarán después de validar esta interacción.',
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
