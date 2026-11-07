import 'package:flutter/material.dart';

import '../view_models/schedule_controller.dart';

class ScheduleScreen extends StatelessWidget {
  final ScheduleController controller;

  const ScheduleScreen({super.key, required this.controller});

  String _getDayName(String dayCode) {
    switch (dayCode) {
      case 'L':
        return 'LUNES';
      case 'M':
        return 'MARTES';
      case 'X':
        return 'MIÉRCOLES';
      case 'J':
        return 'JUEVES';
      case 'V':
        return 'VIERNES';
      default:
        return 'DÍA';
    }
  }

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
              'Horario Académico',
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
                icon: Icon(
                  Icons.account_circle,
                  size: 32,
                  color: controller.isRegistered
                      ? Colors.blue.shade700
                      : Colors.grey.shade600,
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
                  // --- SEZIONE ORARIO ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.blue.shade100,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _getDayName(controller.selectedDay),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Chip(
                              label: Text(
                                controller.isRegistered
                                    ? 'Registrado'
                                    : 'No Registrado',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              backgroundColor: Colors.blue.shade50,
                              side: BorderSide.none,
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
                                'No hay actividades programadas',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          )
                        else
                          ...controller.items.map(
                            (item) => _buildScheduleCard(item),
                          ),
                        const SizedBox(height: 16),
                        // Selettore dei giorni
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: ['L', 'M', 'X', 'J', 'V'].map((day) {
                            final isSelected = controller.selectedDay == day;
                            return GestureDetector(
                              onTap: () => controller.selectDay(day),
                              child: CircleAvatar(
                                radius: 17,
                                backgroundColor: isSelected
                                    ? Colors.blue.shade600
                                    : Colors.grey.shade200,
                                child: Text(
                                  day,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.black87,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Botón VER MÁS
                  ElevatedButton(
                    onPressed: () {},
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
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Botoni di azione
                  _buildActionButton(
                    Icons.search,
                    'Explorar facultad',
                    Colors.blue.shade600,
                  ),
                  const SizedBox(height: 10),
                  _buildActionButton(
                    Icons.location_on,
                    'Llegar a un sitio',
                    Colors.teal.shade600,
                  ),
                  const SizedBox(height: 10),
                  _buildActionButton(
                    Icons.diamond_outlined,
                    'Explorar eventos',
                    Colors.purple.shade600,
                  ),
                  const SizedBox(height: 10),
                  _buildActionButton(
                    Icons.help_outline,
                    'No encuentro lo que quiero hacer',
                    Colors.deepOrange.shade600,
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

  Widget _buildActionButton(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}
