import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

class Account extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.night,
      appBar: KitoAppBar(),
      body: Center(
        child: Text('Account', style: TextStyle(color: AppColors.white)),
      ),
    );
  }
}
