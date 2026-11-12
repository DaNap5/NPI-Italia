import 'package:flutter/material.dart';

import '../view_models/schedule_controller.dart';
import 'action_button.dart';
import 'day_block.dart';
import 'floating_day_picker.dart';

class ScheduleScreen extends StatefulWidget {
  final ScheduleController controller;

  const ScheduleScreen({super.key, required this.controller});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _viewMode = 0;
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _dayKeys = {
    'L': GlobalKey(),
    'M': GlobalKey(),
    'X': GlobalKey(),
    'J': GlobalKey(),
    'V': GlobalKey(),
  };

  bool _isManualScrolling = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_viewMode != 2 || _isManualScrolling) return;

    for (final day in ['L', 'M', 'X', 'J', 'V']) {
      final key = _dayKeys[day];
      if (key?.currentContext != null) {
        final box = key!.currentContext!.findRenderObject() as RenderBox?;
        if (box != null) {
          final position = box.localToGlobal(Offset.zero);
          if (position.dy >= 0 && position.dy <= 300) {
            if (widget.controller.selectedDay != day) {
              widget.controller.selectDay(day);
            }
            break;
          }
        }
      }
    }
  }

  Future<void> _scrollToDay(String dayCode) async {
    widget.controller.selectDay(dayCode);

    if (_viewMode == 2) {
      final key = _dayKeys[dayCode];
      if (key?.currentContext != null) {
        _isManualScrolling = true;
        await Scrollable.ensureVisible(
          key!.currentContext!,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
        );
        _isManualScrolling = false;
      }
    }
  }

  void _handleVerMasPressed() {
    setState(() {
      if (_viewMode < 2) {
        _viewMode++;
      } else {
        _viewMode = 0;
      }
    });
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
                Positioned.fill(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_viewMode == 0) ...[
                          DayBlock(
                            dayCode: widget.controller.selectedDay,
                            controller: widget.controller,
                            showHeaderChip: true,
                            showHorizontalDays: false,
                            isDetailView: false,
                            onDaySelected: _scrollToDay,
                          ),
                        ] else if (_viewMode == 1) ...[
                          DayBlock(
                            dayCode: widget.controller.selectedDay,
                            controller: widget.controller,
                            showHeaderChip: true,
                            showHorizontalDays: true,
                            isDetailView: true,
                            onDaySelected: _scrollToDay,
                          ),
                        ] else ...[
                          ...['L', 'M', 'X', 'J', 'V'].map((day) {
                            return Padding(
                              key: _dayKeys[day],
                              padding: const EdgeInsets.only(bottom: 16.0),
                              child: DayBlock(
                                dayCode: day,
                                controller: widget.controller,
                                showHeaderChip: day == 'L',
                                showHorizontalDays: false,
                                isDetailView: true,
                                onDaySelected: _scrollToDay,
                              ),
                            );
                          }),
                        ],
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _handleVerMasPressed,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF64B5F6),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            _viewMode == 2 ? 'VER MENOS' : 'VER MÁS',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        if (_viewMode == 0) ...[
                          const SizedBox(height: 20),
                          ActionButton(
                            icon: Icons.search,
                            label: 'Explorar facultad',
                            color: Colors.blue.shade600,
                          ),
                          const SizedBox(height: 10),
                          ActionButton(
                            icon: Icons.location_on,
                            label: 'Llegar a un sitio',
                            color: Colors.teal.shade600,
                          ),
                          const SizedBox(height: 10),
                          ActionButton(
                            icon: Icons.diamond_outlined,
                            label: 'Explorar eventos',
                            color: Colors.purple.shade600,
                          ),
                          const SizedBox(height: 10),
                          ActionButton(
                            icon: Icons.help_outline,
                            label: 'No encuentro lo que quiero hacer',
                            color: Colors.deepOrange.shade600,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                if (_viewMode == 2)
                  FloatingDayPicker(
                    selectedDay: widget.controller.selectedDay,
                    onDaySelected: _scrollToDay,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
