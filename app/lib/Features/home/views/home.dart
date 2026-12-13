import 'package:flutter/material.dart';
import 'package:kito/Features/home/widgets/child_card.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

class Home extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: const KitoAppBar(),
      body: ListView(
        children: [
          // Sample data until the children come from the API
          const ChildCard(
            name: 'Full Name',
            crecheName: 'Creche Name',
            checkedIn: '07:45',
          ),
        ],
      ),
    );
  }
}
