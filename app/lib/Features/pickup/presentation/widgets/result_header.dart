import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// The round badge, title and message at the top of a scan result.
class ResultHeader extends StatelessWidget {
  const new({
    super.key,
    required this.badge,
    required this.title,
    required this.message,
    required this.messageStyle,
  });

  final Widget badge;
  final String title;
  final String message;
  final TextStyle messageStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        badge,
        const SizedBox(height: 16),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.night,
          ),
        ),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center, style: messageStyle),
      ],
    );
  }
}
