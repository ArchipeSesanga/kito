import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// Who is collecting the child, with room for their photo.
class CollectorCard extends StatelessWidget {
  const new({super.key, required this.name, required this.role});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 32,
            backgroundColor: AppColors.mist,
            child: Padding(
              padding: EdgeInsets.all(8),
              // Keeps the label inside the circle with large system text
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Photo',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Collector',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.night,
                  ),
                ),
                Text(
                  role,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
