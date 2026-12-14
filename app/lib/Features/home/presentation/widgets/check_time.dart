import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// A check-in or check-out time with its icon.
class CheckTime extends StatelessWidget {
  const new({super.key, required this.icon, required this.label, this.time});

  final IconData icon;
  final String label;
  final String? time;

  @override
  Widget build(BuildContext context) {
    final color = time == null ? AppColors.muted : AppColors.success;

    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        // Lets the text wrap when it is large or the screen is narrow
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: AppColors.muted)),
              Text(
                time ?? '--:--',
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
