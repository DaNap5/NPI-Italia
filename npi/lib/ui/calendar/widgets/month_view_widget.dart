import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';
import '../../utils/calendar_utils.dart';

class MonthViewWidget extends StatelessWidget {
  final DateTime selectedDate;
  final List<Commitment> commitments;
  final ValueChanged<DateTime> onDaySelected;

  const MonthViewWidget({
    super.key,
    required this.selectedDate,
    required this.commitments,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final firstOfMonth = DateTime(selectedDate.year, selectedDate.month);
    final daysInMonth = CalendarUtils.getDaysInMonth(selectedDate);
    final leadingDays = CalendarUtils.getLeadingDays(selectedDate);
    final cellCount = ((leadingDays + daysInMonth + 6) ~/ 7) * 7;

    return Column(
      children: [
        Row(
          children: CalendarUtils.weekDays
            .map((day) => Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(day, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold,))
                    ),
                  ),
                ))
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
            if (dayNumber < 1 || dayNumber > daysInMonth) return const SizedBox.shrink();

            final day = DateTime(selectedDate.year, selectedDate.month, dayNumber);
            final dayCommitments = CalendarUtils.commitmentsForDay(commitments: commitments, day: day);
            final isSelected = CalendarUtils.isSameDay(day, selectedDate);

            return Padding(
              padding: const EdgeInsets.all(2),
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () => onDaySelected(day),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.indigo.shade100 : null,
                    borderRadius: BorderRadius.circular(10),
                    border: isSelected ? Border.all(color: Colors.indigo) : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$dayNumber'),
                      if (dayCommitments.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 3),
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(color: Colors.indigo, borderRadius: BorderRadius.circular(8)),
                          child: Text('${dayCommitments.length}', style: const TextStyle(color: Colors.white, fontSize: 10)),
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
}