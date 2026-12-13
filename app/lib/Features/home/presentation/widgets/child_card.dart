import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kito/Features/home/presentation/widgets/check_time.dart';
import 'package:kito/Features/home/presentation/widgets/child_header.dart';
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
        context.push('/home/pickupCodeView');
      },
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
              Row(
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
            ],
          ),
        ),
      ),
    );
  }
}
