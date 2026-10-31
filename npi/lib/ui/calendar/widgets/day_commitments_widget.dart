import 'package:flutter/material.dart';
import '../../../../domain/models/commitment.dart';
import '../../utils/calendar_utils.dart';
import 'commitment_card.dart';

class DayCommitmentsWidget extends StatelessWidget {
  final DateTime selectedDate;
  final List<Commitment> commitments;

  const DayCommitmentsWidget({super.key, required this.selectedDate, required this.commitments});

  @override
  Widget build(BuildContext context) {
    final dayCommitments = CalendarUtils.commitmentsForDay(commitments: commitments, day: selectedDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        Text(
          'Compromisos del ${CalendarUtils.formatDate(selectedDate)}',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (dayCommitments.isEmpty)
          const ListTile(
            leading: Icon(Icons.event_available, color: Colors.grey),
            title: Text('Sin compromisos para este día.'),
          )
        else
          ...dayCommitments.map((c) => CommitmentCard(commitment: c)),
      ],
    );
  }
}