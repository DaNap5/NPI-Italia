import 'package:flutter/material.dart';
import 'package:npi/domain/models/commitment.dart';

import 'commitment_card.dart';

class DayCommitmentsWidget extends StatelessWidget {
  const DayCommitmentsWidget({super.key, required this.commitments});

  final List<Commitment> commitments;

  @override
  Widget build(BuildContext context) {
    if (commitments.isEmpty) {
      return const Center(child: Text('No hay compromisos para este día.'));
    }

    return ListView.builder(
      itemCount: commitments.length,
      itemBuilder: (context, index) {
        final commitment = commitments[index];
        return CommitmentCard(commitment: commitment);
      },
    );
  }
}
