import 'package:flutter/material.dart';
import 'package:kito/Features/home/presentation/widgets/child_header.dart';
import 'package:kito/core/app_colors.dart';

/// A child to fetch: name, crèche and how long the code lasts.
class PickupCard extends StatelessWidget {
  const new({
    super.key,
    required this.name,
    required this.crecheName,
    required this.detail,
    this.onTap,
  });

  final String name;
  final String crecheName;
  final String detail;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        color: AppColors.white,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ChildHeader(name: name, crecheName: crecheName),
              const Divider(color: AppColors.line, height: 24),
              Text(detail, style: const TextStyle(color: AppColors.night)),
            ],
          ),
        ),
      ),
    );
  }
}
