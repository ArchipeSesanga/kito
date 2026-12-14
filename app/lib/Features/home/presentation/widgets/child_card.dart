import 'package:flutter/material.dart';
import 'package:kito/Features/home/presentation/widgets/check_time.dart';
import 'package:kito/core/app_colors.dart';

/// One of my children: a purple header, today's times, and a way to make a
/// pickup code.
class ChildCard extends StatelessWidget {
  const new({
    super.key,
    required this.name,
    required this.crecheName,
    this.onTap,
    this.checkedIn,
    this.checkedOut,
  });

  final String name;
  final String crecheName;
  final VoidCallback? onTap;

  /// Null until the child has been checked in or out.
  final String? checkedIn;
  final String? checkedOut;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias, // keeps the header inside the corners
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Ink(
              color: AppColors.gatePurple,
              child: ListTile(
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.gatePurple,
                  child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
                ),
                title: Text(
                  name,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  crecheName,
                  style: const TextStyle(color: AppColors.white),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: CheckTime(
                      icon: Icons.login,
                      label: 'Checked in',
                      time: checkedIn,
                    ),
                  ),
                  Expanded(
                    child: CheckTime(
                      icon: Icons.logout,
                      label: 'Checked out',
                      time: checkedOut,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.line, height: 1),
            const Padding(
              padding: EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.qr_code_2, color: AppColors.gatePurple),
                  SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'New pickup code',
                      style: TextStyle(
                        color: AppColors.gatePurple,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
