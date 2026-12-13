import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/core/app_colors.dart';

/// One child on the home screen: name, crèche and today's times.
class ChildCard extends StatelessWidget {
  const new({
    super.key,
    required this.name,
    required this.crecheName,
    this.checkedIn,
    this.checkedOut,
  });

  final String name;
  final String crecheName;

  /// Null until the child has been checked in or out.
  final String? checkedIn;
  final String? checkedOut;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.push('/childDetails');
      },
      child: Card(
        color: AppColors.white,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ListTile(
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
              ),
              const Divider(color: AppColors.line, height: 24),
              Row(
                children: [
                  Expanded(
                    child: _Time(
                      icon: Icons.login,
                      label: 'Checked in',
                      time: checkedIn,
                    ),
                  ),
                  Expanded(
                    child: _Time(
                      icon: Icons.logout,
                      label: 'Checked out',
                      time: checkedOut,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Time extends StatelessWidget {
  const new({required this.icon, required this.label, this.time});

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
        Column(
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
      ],
    );
  }
}
