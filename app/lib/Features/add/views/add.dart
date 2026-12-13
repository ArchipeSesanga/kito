import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

class Add extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.night,
      body: Center(
        child: Text('Add', style: TextStyle(color: AppColors.white)),
      ),
    );
  }
}
