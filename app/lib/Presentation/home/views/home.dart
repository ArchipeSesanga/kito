import 'package:flutter/material.dart';
import 'package:kito/Presentation/home/widgets/child_card.dart';
import 'package:kito/core/app_colors.dart';

class Home extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.night,
      appBar: AppBar(
        backgroundColor: AppColors.gatePurple,
        actions: [
          CircleAvatar(
            //will contain the user' profile picture
          ),
        ],
      ),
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
