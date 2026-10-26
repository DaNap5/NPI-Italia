import 'package:flutter/material.dart';

import '../../../domain/models/commitment.dart';
import '../view_models/calendar_view_model.dart';

class CalendarScreen extends StatefulWidget {
  final String userCourseId;

  const CalendarScreen({
    super.key,
    this.userCourseId = 'GII_1', // Por defecto 1º GII
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final CalendarViewModel _viewModel = CalendarViewModel();
  late String _selectedCourseId;
  bool _isLoading = true;
  Commitment? _nextCommitment;

  @override
  void initState() {
    super.initState();
    _selectedCourseId = widget.userCourseId;
    _loadNextCommitment();
  }

  Future<void> _loadNextCommitment() async {
    setState(() => _isLoading = true);
    final commitment = await _viewModel.getNextCommitment(
      userCourseId: _selectedCourseId,
    );
    if (mounted) {
      setState(() {
        _nextCommitment = commitment;
        _isLoading = false;
      });
    }
  }

  String _formatDateTime(DateTime dt) {
    final dateStr =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
    final timeStr =
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    return '$dateStr a las $timeStr h';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendario - Próximo Compromiso'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Selector de Curso (para comprobar la separación entre calendarios)
            Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Calendario activo:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    DropdownButton<String>(
                      value: _selectedCourseId,
                      items: const [
                        DropdownMenuItem(
                          value: 'GII_1',
                          child: Text('1º Grado Informática'),
                        ),
                        DropdownMenuItem(
                          value: 'GII_2',
                          child: Text('2º Grado Informática'),
                        ),
                        DropdownMenuItem(
                          value: 'SIN_EVENTOS',
                          child: Text('Sin compromisos'),
                        ),
                      ],
                      onChanged: (newVal) {
                        if (newVal != null) {
                          setState(() => _selectedCourseId = newVal);
                          _loadNextCommitment();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Próximo Compromiso:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // Muestra del Próximo Compromiso o Estado Informativo Vacío (TASK-55)
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _nextCommitment != null
                ? Card(
                    color: Colors.indigo.shade50,
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.class_,
                                color: Colors.indigo,
                                size: 28,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _nextCommitment!.title,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.indigo,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                color: Colors.indigo,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatDateTime(_nextCommitment!.dateTime),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.indigo,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _nextCommitment!.location,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )
                : Card(
                    color: Colors.grey.shade100,
                    child: const Padding(
                      padding: EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          Icon(
                            Icons.event_available,
                            size: 48,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No tienes próximos compromisos en tu calendario.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
