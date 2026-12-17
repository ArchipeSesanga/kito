import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Who is collecting the child, with room for their photo.
class CollectorCard extends StatelessWidget {
  const new({super.key, required this.name, required this.role});

  final String name;
  final String role;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: lineColor),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: mist,
            child: Padding(
              padding: const EdgeInsets.all(8),
              // Keeps the label inside the circle with large system text
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  t.pickup.photo,
                  style: const TextStyle(fontSize: 12, color: mutedColor),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.pickup.collector,
                  style: const TextStyle(fontSize: 12, color: mutedColor),
                ),
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: night,
                  ),
                ),
                Text(
                  role,
                  style: const TextStyle(fontSize: 13, color: mutedColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
