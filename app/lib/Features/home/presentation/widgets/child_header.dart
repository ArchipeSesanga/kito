import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// Avatar, child's name and crèche at the top of a child card.
class ChildHeader extends StatelessWidget {
  const new({super.key, required this.name, required this.crecheName});

  final String name;
  final String crecheName;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: AppColors.mist,
        foregroundColor: AppColors.gatePurple,
        child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
      ),
      title: Text(
        name,
        style: const TextStyle(
          color: AppColors.night,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        crecheName,
        style: const TextStyle(color: AppColors.muted),
      ),
    );
  }
}
