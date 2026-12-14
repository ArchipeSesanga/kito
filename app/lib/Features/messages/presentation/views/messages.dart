import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';

/// Placeholder until chat is built.
class Messages extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.night,
      appBar: KitoAppBar(),
      body: Center(
        child: Text(
          'Messages are coming soon',
          style: TextStyle(color: AppColors.white),
        ),
      ),
    );
  }
}
