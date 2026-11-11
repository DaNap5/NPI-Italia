import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';

import 'utils/calendar_utils.dart';

class MonthViewWidget extends StatelessWidget {
  const MonthViewWidget({
    super.key,
    required this.selectedDate,
    required this.commitments,
  });

  final DateTime selectedDate;
  final List<Commitment> commitments;

  @override
  Widget build(BuildContext context) {
    final daysInMonth = CalendarUtils.getDaysInMonth(selectedDate);
    final leadingDays = CalendarUtils.getLeadingDays(selectedDate);

    return GridView.builder(
      padding: const EdgeInsets.all(8.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 0.8,
      ),
      itemCount: daysInMonth + leadingDays,
      itemBuilder: (context, index) {
        if (index < leadingDays) {
          return const SizedBox.shrink();
        }
        final dayNumber = index - leadingDays + 1;
        final day = DateTime(selectedDate.year, selectedDate.month, dayNumber);
        final dayCommitments = CalendarUtils.commitmentsForDay(
          commitments: commitments,
          day: day,
        );

        return Card(
          margin: const EdgeInsets.all(2.0),
          child: Padding(
            padding: const EdgeInsets.all(4.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$dayNumber',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (dayCommitments.isNotEmpty)
                  Expanded(
                    child: ListView.builder(
                      itemCount: dayCommitments.length,
                      itemBuilder: (context, cIndex) {
                        return Text(
                          dayCommitments[cIndex].title,
                          style: const TextStyle(fontSize: 10),
                          overflow: TextOverflow.ellipsis,
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
