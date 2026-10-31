import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';
import '../view_models/calendar_view_model.dart';
import 'utils/calendar_utils.dart';

//import 'gestures/calendar_gesture_wrapper.dart'; ///Insert when gesture are implemented

import 'calendar_header.dart';
import 'week_view_widget.dart';
import 'month_view_widget.dart';
import 'day_commitments_widget.dart';

enum CalendarDisplayMode { week, month }

class CalendarScreen extends StatefulWidget {
  final String userCourseId;
  final CalendarViewModel? viewModel;
  final DateTime? initialDate;

  const CalendarScreen({
    super.key,
    this.userCourseId = 'GII_1',
    this.viewModel,
    this.initialDate,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarViewModel _viewModel = widget.viewModel ?? CalendarViewModel();
  late String _selectedCourseId;
  late DateTime _selectedDate;
  CalendarDisplayMode _displayMode = CalendarDisplayMode.week;
  
  List<Commitment> _commitments = [];
  bool _isLoading = true;
  Object? _loadError;
  int _loadRequest = 0;

  @override
  void initState() {
    super.initState();
    _selectedCourseId = widget.userCourseId;
    final initialDate = widget.initialDate ?? DateTime.now();
    _selectedDate = DateTime(initialDate.year, initialDate.month, initialDate.day);
    _loadCommitments();
  }

  Future<void> _loadCommitments() async {
    final request = ++_loadRequest;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final commitments = switch (_displayMode) {
        CalendarDisplayMode.week => await _viewModel.getCommitmentsForWeek(
            userCourseId: _selectedCourseId,
            selectedDate: _selectedDate,
          ),
        CalendarDisplayMode.month => await _viewModel.getCommitmentsForMonth(
            userCourseId: _selectedCourseId,
            selectedDate: _selectedDate,
          ),
      };

      if (!mounted || request != _loadRequest) return;
      setState(() {
        _commitments = commitments;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted || request != _loadRequest) return;
      setState(() {
        _loadError = error;
        _isLoading = false;
      });
    }
  }

  void _changePeriod(int amount) {
    setState(() {
      _selectedDate = switch (_displayMode) {
        CalendarDisplayMode.week => _selectedDate.add(Duration(days: amount * 7)),
        CalendarDisplayMode.month => DateTime(_selectedDate.year, _selectedDate.month + amount, 1),
      };
    });
    _loadCommitments()
  }

  void _changeDisplayMode(CalendarDisplayMode mode) {
    if (_displayMode == mode) return;
    setState(() => _displayMode = mode);
    _loadCommitments();
  }

  String get _periodLabel {
    if (_displayMode == CalendarDisplayMode.week) {
      final weekStart = CalendarUtils.getWeekStart(_selectedDate);
      final weekEnd = weekStart.add(const Duration(days: 6));
      return '${CalendarUtils.formatDate(weekStart)} – ${CalendarUtils.formatDate(weekEnd)}';
    }
    return '${CalendarUtils.monthNames[_selectedDate.month - 1]} ${_selectedDate.year}';
  }

  Widget _buildContent() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No se pudo cargar el calendario: $_loadError'),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: _loadCommitments, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    if (_displayMode == CalendarDisplayMode.week) {
      return WeekViewWidget(
        weekStart: CalendarUtils.getWeekStart(_selectedDate),
        commitments: _commitments,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MonthViewWidget(
          selectedDate: _selectedDate,
          commitments: _commitments,
          onDaySelected: (day) => setState(() => _selectedDate = day),
        ),
        DayCommitmentsWidget(
          selectedDate: _selectedDate,
          commitments: _commitments,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi calendario')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CalendarHeader(
                selectedCourseId: _selectedCourseId,
                displayMode: _displayMode,
                onCourseChanged: (courseId) {
                  if (courseId != null) {
                    setState(() => _selectedCourseId = courseId);
                    _loadCommitments();
                  }
                },
                onDisplayModeChanged: _changeDisplayMode,
                periodLabel: _periodLabel,
                onPrevious: () => _changePeriod(-1),
                onNext: () => _changePeriod(1),
              ),
              const Divider(),
              Expanded(
                child: _isLoading || _loadError != null
                    ? _buildContent()
                    : SingleChildScrollView(child: _buildContent()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}