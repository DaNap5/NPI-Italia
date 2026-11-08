import 'package:flutter/material.dart';

import '../view_models/schedule_controller.dart';

class ScheduleScreen extends StatefulWidget {
  final ScheduleController controller;

  const ScheduleScreen({super.key, required this.controller});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _isExpanded = false;
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _dayKeys = {
    'L': GlobalKey(),
    'M': GlobalKey(),
    'X': GlobalKey(),
    'J': GlobalKey(),
    'V': GlobalKey(),
  };

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToDay(String dayCode) {
    widget.controller.selectDay(dayCode);

    if (_isExpanded) {
      final key = _dayKeys[dayCode];
      if (key != null && key.currentContext != null) {
        Scrollable.ensureVisible(
          key.currentContext!,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
      }
    }
  }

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
      listenable: widget.controller,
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
                tooltip: widget.controller.isRegistered
                    ? 'Usuario Registrado'
                    : 'Usuario No Registrado',
                icon: Icon(
                  Icons.account_circle,
                  size: 32,
                  color: widget.controller.isRegistered
                      ? Colors.blue.shade700
                      : Colors.grey.shade600,
                ),
                onPressed: () => widget.controller.toggleUserMode(),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: Stack(
              children: [
                // --- CONTENUTO PRINCIPALE ---
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!_isExpanded) ...[
                          // --- VISTA CONTRATTA (Singolo giorno + griglia orizzontale) ---
                          _buildDayBlock(
                            widget.controller.selectedDay,
                            showHeaderChip: true,
                            showHorizontalDays: true,
                          ),
                        ] else ...[
                          // --- VISTA ESPANSA (Tutti i giorni della settimana) ---
                          ...['L', 'M', 'X', 'J', 'V'].map((day) {
                            return Padding(
                              key: _dayKeys[day],
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: _buildDayBlock(
                                day,
                                showHeaderChip: day == 'L',
                                showHorizontalDays: false,
                              ),
                            );
                          }),
                        ],

                        const SizedBox(height: 12),

                        // --- PULSANTE VER MÁS / VER MENOS ---
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _isExpanded = !_isExpanded;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF64B5F6),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            _isExpanded ? 'VER MENOS' : 'VER MÁS',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),

                        // --- PULSANTI INFERIORI (Visibili solo se NON espanso) ---
                        if (!_isExpanded) ...[
                          const SizedBox(height: 20),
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
                      ],
                    ),
                  ),
                ),

                // --- BARRA VERTICALE FLOTANTE DEI GIORNI (Solo in vista ESPANSA) ---
                if (_isExpanded)
                  Positioned(
                    top: 20,
                    right: 16,
                    child: Material(
                      elevation: 6,
                      borderRadius: BorderRadius.circular(24),
                      shadowColor: Colors.black.withValues(alpha: 0.15),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: Colors.blue.shade100,
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: ['L', 'M', 'X', 'J', 'V'].map((day) {
                            final isSelected =
                                widget.controller.selectedDay == day;
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 4.0,
                              ),
                              child: GestureDetector(
                                onTap: () => _scrollToDay(day),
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
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayBlock(
    String dayCode, {
    bool showHeaderChip = false,
    bool showHorizontalDays = true,
  }) {
    final items = widget.controller.getItemsForDay(dayCode);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _getDayName(dayCode),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              if (showHeaderChip)
                Chip(
                  label: Text(
                    widget.controller.isRegistered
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
          if (items.isEmpty)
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
            ...items.map((item) => _buildScheduleCard(item)),

          // --- GRILLIA HORIZONTAL (Solo in vista contratta) ---
          if (showHorizontalDays) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: ['L', 'M', 'X', 'J', 'V'].map((day) {
                final isSelected = widget.controller.selectedDay == day;
                return GestureDetector(
                  onTap: () => _scrollToDay(day),
                  child: CircleAvatar(
                    radius: 17,
                    backgroundColor: isSelected
                        ? Colors.blue.shade600
                        : Colors.grey.shade200,
                    child: Text(
                      day,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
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
