import 'package:flutter/material.dart';
import 'package:kito/Features/home/presentation/widgets/child_card.dart';

/// The Kids tab on Home.
class KidsTab extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        // Sample data until the children come from the API
        ChildCard(
          name: 'Full Name',
          crecheName: 'Creche Name',
          checkedIn: '07:45',
        ),
      ],
    );
  }
}
