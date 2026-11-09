import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';

import 'commitment_card.dart';
import 'utils/calendar_utils.dart';

class WeekViewWidget extends StatelessWidget {
  const WeekViewWidget({
    super.key,
    required this.selectedDate,
    required this.commitments,
  });

  final DateTime selectedDate;
  final List<Commitment> commitments;

  @override
  Widget build(BuildContext context) {
    final startOfWeek = CalendarUtils.getWeekStart(selectedDate);
    final weekDays = List.generate(
      7,
      (index) => startOfWeek.add(Duration(days: index)),
    );

    return ListView.builder(
      itemCount: 7,
      itemBuilder: (context, index) {
        final day = weekDays[index];
        final dayCommitments = CalendarUtils.commitmentsForDay(
          commitments: commitments,
          day: day,
        );

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${CalendarUtils.weekDays[index]} - ${CalendarUtils.formatDate(day)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Divider(),
                if (dayCommitments.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      'Sin compromisos',
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                else
                  ...dayCommitments.map(
                    (commitment) => CommitmentCard(commitment: commitment),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
