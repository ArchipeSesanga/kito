import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// A purple circle with up to two initials, like "TN" for Thandi Nkosi.
class InitialsAvatar extends StatelessWidget {
  const new({super.key, required this.name, this.radius = 22});

  final String name;
  final double radius;

  static String initialsOf(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    // The name is read out next to it, so the letters are skipped
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: AppColors.gatePurple,
        foregroundColor: AppColors.white,
        child: Text(initialsOf(name)),
      ),
    );
  }
}
