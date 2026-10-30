import 'package:flutter/material.dart';

import '../../../domain/models/commitment.dart';
import '../view_models/calendar_view_model.dart';

enum _CalendarDisplayMode { week, month }

class CalendarScreen extends StatefulWidget {
  final String userCourseId;
  final CalendarViewModel? viewModel;
  final DateTime? initialDate;

  const CalendarScreen({
    super.key,
    this.userCourseId = 'GII_1', // Por defecto 1º GII
    this.viewModel,
    this.initialDate,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late final CalendarViewModel _viewModel =
      widget.viewModel ?? CalendarViewModel();
  late String _selectedCourseId;
  late DateTime _selectedDate;
  _CalendarDisplayMode _displayMode = _CalendarDisplayMode.week;
  List<Commitment> _commitments = [];
  bool _isLoading = true;
  Object? _loadError;
  int _loadRequest = 0;

  static const _monthNames = [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  static const _weekDays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  @override
  void initState() {
    super.initState();
    _selectedCourseId = widget.userCourseId;
    final initialDate = widget.initialDate ?? DateTime.now();
    _selectedDate =
        DateTime(initialDate.year, initialDate.month, initialDate.day);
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
        _CalendarDisplayMode.week => await _viewModel.getCommitmentsForWeek(
            userCourseId: _selectedCourseId,
            selectedDate: _selectedDate,
          ),
        _CalendarDisplayMode.month => await _viewModel.getCommitmentsForMonth(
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
        _CalendarDisplayMode.week =>
          _selectedDate.add(Duration(days: amount * 7)),
        _CalendarDisplayMode.month =>
          DateTime(_selectedDate.year, _selectedDate.month + amount, 1),
      };
    });
    _loadCommitments();
  }

  void _changeDisplayMode(_CalendarDisplayMode mode) {
    if (_displayMode == mode) return;
    setState(() => _displayMode = mode);
    _loadCommitments();
  }

  DateTime get _weekStart => DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day - (_selectedDate.weekday - DateTime.monday),
      );

  DateTime get _weekEnd => _weekStart.add(const Duration(days: 6));

  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  String get _periodLabel {
    if (_displayMode == _CalendarDisplayMode.week) {
      return '${_formatDate(_weekStart)} – ${_formatDate(_weekEnd)}';
    }
    return '${_monthNames[_selectedDate.month - 1]} ${_selectedDate.year}';
  }

  bool _isSameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  List<Commitment> _commitmentsForDay(DateTime day) => _commitments
      .where((commitment) => _isSameDay(commitment.dateTime, day))
      .toList();

  Widget _buildCourseSelector() {
    return Align(
      alignment: Alignment.centerRight,
      child: DropdownButton<String>(
        value: _selectedCourseId,
        items: const [
          DropdownMenuItem(
            value: 'GII_1',
            child: Text('1.º Grado Informática'),
          ),
          DropdownMenuItem(
            value: 'GII_2',
            child: Text('2.º Grado Informática'),
          ),
          DropdownMenuItem(
            value: 'SIN_EVENTOS',
            child: Text('Sin compromisos'),
          ),
        ],
        onChanged: (courseId) {
          if (courseId == null) return;
          setState(() => _selectedCourseId = courseId);
          _loadCommitments();
        },
      ),
    );
  }

  Widget _buildDisplayModeSelector() {
    return SegmentedButton<_CalendarDisplayMode>(
      segments: const [
        ButtonSegment(
          value: _CalendarDisplayMode.week,
          label: Text('Semana'),
          icon: Icon(Icons.view_week_outlined),
        ),
        ButtonSegment(
          value: _CalendarDisplayMode.month,
          label: Text('Mes'),
          icon: Icon(Icons.calendar_month_outlined),
        ),
      ],
      selected: {_displayMode},
      onSelectionChanged: (selection) => _changeDisplayMode(selection.first),
    );
  }

  Widget _buildPeriodNavigation() {
    return Row(
      children: [
        IconButton(
          tooltip: _displayMode == _CalendarDisplayMode.week
              ? 'Semana anterior'
              : 'Mes anterior',
          onPressed: () => _changePeriod(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            _periodLabel,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        IconButton(
          tooltip: _displayMode == _CalendarDisplayMode.week
              ? 'Semana siguiente'
              : 'Mes siguiente',
          onPressed: () => _changePeriod(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _buildCommitmentCard(Commitment commitment) {
    final time =
        '${commitment.dateTime.hour.toString().padLeft(2, '0')}:${commitment.dateTime.minute.toString().padLeft(2, '0')}';

    return Card(
      child: ListTile(
        leading: const Icon(Icons.event, color: Colors.indigo),
        title: Text(commitment.title),
        subtitle: Text('${time} · ${commitment.location}'),
      ),
    );
  }

  Widget _buildDaySection(DateTime day) {
    final dayCommitments = _commitmentsForDay(day);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${_weekDays[day.weekday - 1]}  ${_formatDate(day)}',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (dayCommitments.isEmpty)
            const ListTile(
              dense: true,
              leading: Icon(Icons.event_busy, color: Colors.grey),
              title: Text('Sin compromisos'),
            )
          else
            ...dayCommitments.map(_buildCommitmentCard),
        ],
      ),
    );
  }

  Widget _buildWeekView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(
        7,
        (index) => _buildDaySection(_weekStart.add(Duration(days: index))),
      ),
    );
  }

  Widget _buildMonthGrid() {
    final firstOfMonth = DateTime(_selectedDate.year, _selectedDate.month);
    final daysInMonth = DateTime(
      _selectedDate.year,
      _selectedDate.month + 1,
      0,
    ).day;
    final leadingDays = firstOfMonth.weekday - DateTime.monday;
    final cellCount = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;

    return Column(
      children: [
        Row(
          children: _weekDays
              .map(
                (day) => Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        day,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cellCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final dayNumber = index - leadingDays + 1;
            if (dayNumber < 1 || dayNumber > daysInMonth) {
              return const SizedBox.shrink();
            }

            final day = DateTime(
              _selectedDate.year,
              _selectedDate.month,
              dayNumber,
            );
            final dayCommitments = _commitmentsForDay(day);
            final isSelected = _isSameDay(day, _selectedDate);

            return Padding(
              padding: const EdgeInsets.all(2),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _selectedDate = day),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.indigo.shade100 : null,
                    borderRadius: BorderRadius.circular(10),
                    border:
                        isSelected ? Border.all(color: Colors.indigo) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$dayNumber'),
                      if (dayCommitments.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.indigo,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${dayCommitments.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildMonthDayCommitments() {
    final commitments = _commitmentsForDay(_selectedDate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'Compromisos del ${_formatDate(_selectedDate)}',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (commitments.isEmpty)
          const ListTile(
            leading: Icon(Icons.event_available, color: Colors.grey),
            title: Text('Sin compromisos para este día.'),
          )
        else
          ...commitments.map(_buildCommitmentCard),
      ],
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('No se pudo cargar el calendario: $_loadError'),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _loadCommitments,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (_displayMode == _CalendarDisplayMode.week) {
      return _buildWeekView();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_buildMonthGrid(), _buildMonthDayCommitments()],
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
              _buildCourseSelector(),
              const SizedBox(height: 8),
              _buildDisplayModeSelector(),
              const SizedBox(height: 8),
              _buildPeriodNavigation(),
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
