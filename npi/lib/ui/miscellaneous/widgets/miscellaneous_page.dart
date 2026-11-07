import 'package:flutter/material.dart';

class MiscellaneousPage extends StatelessWidget {
  const MiscellaneousPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Lista de opciones
    final List<Map<String, dynamic>> opciones = [
      {'titulo': 'Comedor', 'icono': Icons.restaurant},
      {'titulo': 'Public Transport', 'icono': Icons.directions_bus},
      {'titulo': 'Certification', 'icono': Icons.description},
      {'titulo': 'Opción 4', 'icono': Icons.widgets_outlined},
      {'titulo': 'Opción 5', 'icono': Icons.widgets_outlined},
      {'titulo': 'Opción 6', 'icono': Icons.widgets_outlined},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Otros servicios'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16.0,
            vertical: 10.0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Encabezado
              Row(
                children: const [
                  Icon(
                    Icons.help_outline,
                    color: Colors.redAccent,
                    size: 32,
                  ),
                  SizedBox(width: 8),
                  Text(
                    '¿Qué quiere hacer?',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Barra de búsqueda
              TextField(
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search bar',
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 12,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Grilla de opciones
              Expanded(
                child: GridView.builder(
                  itemCount: opciones.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2,
                  ),
                  itemBuilder: (context, index) {
                    final item = opciones[index];

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: BorderSide(
                          color: Colors.grey.shade300,
                        ),
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          // Acción al presionar la tarjeta
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              item['icono'] as IconData,
                              size: 48,
                              color: Colors.black87,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              item['titulo'] as String,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}