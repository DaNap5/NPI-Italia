import 'package:flutter/material.dart';

import '../view_models/schedule_controller.dart';

class HomeMockupScreen extends StatelessWidget {
  final ScheduleController controller;

  const HomeMockupScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF8FAFC),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            title: const Text(
              'Inicio',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            actions: [
              IconButton(
                tooltip: controller.isRegistered
                    ? 'Usuario Registrado'
                    : 'Usuario No Registrado',
                icon: Stack(
                  children: [
                    Icon(
                      Icons.account_circle,
                      size: 32,
                      color: controller.isRegistered
                          ? Colors.blue.shade700
                          : Colors.grey.shade600,
                    ),
                    if (controller.isRegistered)
                      const Positioned(
                        right: 0,
                        top: 0,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: Colors.redAccent,
                        ),
                      ),
                  ],
                ),
                onPressed: () => controller.toggleUserMode(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // --- CARD VISTA RAPIDA DEL GIORNO ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.blue.shade100,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Intestazione Data in alto
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Lun 20/11',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF334155),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                controller.isRegistered
                                    ? 'Registrado'
                                    : 'Invitado',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (controller.isLoading)
                          const Center(child: CircularProgressIndicator())
                        else if (controller.items.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Text(
                                'No hay actividades para hoy',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ...controller.items.map(
                            (item) => _buildScheduleCard(item),
                          ),

                        const SizedBox(height: 8),

                        // --- PULSANTE VER MÁS INTEGRATO NELLA CARD (al posto dello slider) ---
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => Scaffold(
                                  appBar: AppBar(title: const Text('Horario')),
                                  body: controller.items.isEmpty
                                      ? const Center(
                                          child: Text(
                                            'No hay actividades para hoy',
                                          ),
                                        )
                                      : ListView(
                                          padding: const EdgeInsets.all(16),
                                          children: controller.items
                                              .map(_buildScheduleCard)
                                              .toList(),
                                        ),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF64B5F6),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Text(
                            'VER MÁS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- MENU AZIONI INFERIORI ---
                  _buildActionButton(
                    icon: Icons.search,
                    label: 'Explorar facultad',
                    color: Colors.blue.shade600,
                  ),
                  const SizedBox(height: 10),

                  _buildActionButton(
                    icon: Icons.location_on,
                    label: 'Llegar a un sitio',
                    color: Colors.teal.shade600,
                  ),
                  const SizedBox(height: 10),

                  _buildActionButton(
                    icon: Icons.diamond_outlined,
                    label: 'Explorar eventos',
                    color: Colors.purple.shade600,
                  ),
                  const SizedBox(height: 10),

                  _buildActionButton(
                    icon: Icons.help_outline,
                    label: 'No encuentro lo que quiero hacer',
                    color: Colors.deepOrange.shade600,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildScheduleCard(ScheduleItem item) {
    final color = item.isEvent ? Colors.purple : Colors.blue;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.shade200),
      ),
      child: Row(
        children: [
          if (item.isEvent) ...[
            Icon(Icons.music_note, color: color.shade700, size: 24),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.time,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: color.shade800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  item.title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color.shade900,
                  ),
                ),
                Text(
                  item.subtitle,
                  style: TextStyle(fontSize: 11, color: color.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
