import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// When the pickup code expires.
class ValidUntil extends StatelessWidget {
  const new({super.key, required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Valid until $time',
      style: const TextStyle(
        color: AppColors.deepPurple,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
