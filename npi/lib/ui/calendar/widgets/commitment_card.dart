import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';

import 'utils/calendar_utils.dart';

class CommitmentCard extends StatelessWidget {
  final Commitment commitment;

  const CommitmentCard({super.key, required this.commitment});

  @override
  Widget build(BuildContext context) {
    final timeString = CalendarUtils.formatTime(commitment.dateTime);
    return Card(
      child: ListTile(
        leading: const Icon(Icons.event, color: Colors.indigo),
        title: Text(commitment.title),
        subtitle: Text('$timeString • ${commitment.location}'),
      ),
    );
  }
}
