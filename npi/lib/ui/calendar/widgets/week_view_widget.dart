import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';
import '../../utils/calendar_utils.dart';
import 'commitment_card.dart';

class WeekViewWidget extends StatelessWidget {
  final DateTime weekStart;
  final List<Commitment> commitments;

  const WeekViewWidget({super.key, required this.weekStart, required this.commitments});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: List.generate(7, (index) {
        final day = weekStart.add(Duration(days: index));
        final dayCommitments = CalendarUtils.commitmentsForDay(commitments: commitments, day: day);

        return Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Text(
                  '${CalendarUtils.weekDays[day.weekday - 1]} ${CalendarUtils.formatDate(day)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                if (dayCommitments.isEmpty)
                  const ListTile(
                    dense: true,
                    leading: Icon(Icons.event_busy, color: Colors.grey),
                    child: Text('Sin compromisos.'),
                  )
                else
                  ...dayCommitments.map((c) => CommitmentCard(commitment: c))
            ],
          ),
        );
      }),
    );
  }
}