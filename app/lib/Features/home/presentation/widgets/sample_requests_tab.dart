import 'package:flutter/material.dart';
import 'package:kito/Features/collectors/presentation/widgets/collector_request_card.dart';

/// Sample Requests tab until sign-in exists.
/// Swap it for RequestsTab() in home.dart to load real requests.
class SampleRequestsTab extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        CollectorRequestCard(
          requesterName: 'Full Name',
          sentAt: DateTime.now().subtract(const Duration(minutes: 5)),
          onApprove: () {}, // does nothing on sample data
          onDecline: () {},
        ),
        const SizedBox(height: 12),
        CollectorRequestCard(
          requesterName: 'Full Name',
          childName: 'Child Name',
          sentAt: DateTime.now().subtract(const Duration(hours: 1)),
          onApprove: () {},
          onDecline: () {},
        ),
      ],
    );
  }
}
