import 'package:flutter/material.dart';

import 'period_navigation_widget.dart';
import '../calendar_screen.dart' show CalendarDisplayMode; ///enum CalendarDisplayMode { week, month }

class CalendarHeader extends StatelessWidget {
  // =====================================================================
  // TODO(auth/profile): DELETE WHEN  _TemporaryCourseSelector IS REMOVED
  // =====================================================================
  final String selectedCourseId;
  final ValueChanged<String?> onCourseChanged;
  // =====================================================================
  final CalendarDisplayMode displayMode;
  final ValueChanged<CalendarDisplayMode> onDisplayModeChanged;

  final String periodLabel;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const CalendarHeader({
    super.key,
    // =====================================================================
    // TODO(auth/profile): DELETE WHEN  _TemporaryCourseSelector IS REMOVED
    // =====================================================================
    required this.selectedCourseId,
    required this.onCourseChanged,
    // =====================================================================
    required this.displayMode,
    required this.onDisplayModeChanged,
    required this.periodLabel,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // =====================================================================
        // TODO(auth/profile): TEMPORARY SELECTOR - DELETE WHEN PROFILES ARE READY
        // =====================================================================
        _TemporaryCourseSelector(
          selectedCourseId: selectedCourseId,
          onCourseChanged: onCourseChanged,
        ),
        // =====================================================================
        const SizedBox(height: 8),
        SegmentedButton<CalendarDisplayMode>(
          segments: const [
            ButtonSegment(
              value: CalendarDisplayMode.week,
              label: Text('Semana'),
              icon: Icon(Icons.view_week_outlined),
            ),
            ButtonSegment(
              value: CalendarDisplayMode.month,
              label: Text('Mes'),
              icon: Icon(Icons.calendar_month_outlined),
            ),
          ],
          selected: {displayMode},
          onSelectionChanged: (selection) => onDisplayModeChanged(selection.first),
        ),
        const SizedBox(height: 8),
        PeriodNavigationWidget(
          periodLabel: periodLabel,
          previousTooltip: displayMode == CalendarDisplayMode.week ? 'Semana anterior' : 'Mes anterior',
          nextTooltip: displayMode == CalendarDisplayMode.week ? 'Semana siguiente' : 'Mes siguiente',
          onPrevious: onPrevious,
          onNext: onNext,
        ),
      ],
    );
  }
}
// =============================================================================
// TODO(auth/profile): TEMPORARY SELECTOR - DELETE WHEN PROFILES ARE READY
// =============================================================================
// Remove this block once user profile/session management is fully integrated.
// The course/user ID should be resolved directly from the session state
// instead of being selected manually inside the calendar view.
// =============================================================================
class _TemporaryCourseSelector extends StatelessWidget {
  final String selectedCourseId;
  final ValueChanged<String?> onCourseChanged;

  const _TemporaryCourseSelector({
    required this.selectedCourseId,
    required this.onCourseChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight,
      child: DropdownButton<String>(
        value: selectedCourseId,
        items: const [
          DropdownMenuItem(value: 'GII_1', child: Text('1.º Grado Informática')),
          DropdownMenuItem(value: 'GII_2', child: Text('2.º Grado Informática')),
          DropdownMenuItem(value: 'SIN_EVENTOS', child: Text('Sin compromisos')),
        ],
        onChanged: onCourseChanged,
      ),
    );
  }
}
// =============================================================================