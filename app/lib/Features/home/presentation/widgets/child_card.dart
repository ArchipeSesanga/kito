import 'package:flutter/material.dart';
import 'package:kito/Features/home/presentation/widgets/check_time.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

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
    final t = context.t;
    return Card(
      color: white,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias, // keeps the header inside the corners
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Ink(
              color: gatePurple,
              child: ListTile(
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: white,
                  foregroundColor: gatePurple,
                  child: Text(name.isEmpty ? '?' : name[0].toUpperCase()),
                ),
                title: Text(
                  name,
                  style: const TextStyle(
                    color: white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  crecheName,
                  style: const TextStyle(color: white),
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
                      label: t.home.checkedIn,
                      time: checkedIn,
                    ),
                  ),
                  Expanded(
                    child: CheckTime(
                      icon: Icons.logout,
                      label: t.home.checkedOut,
                      time: checkedOut,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(color: lineColor, height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.qr_code_2, color: gatePurple),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      t.pickupCode.newCode,
                      style: const TextStyle(
                        color: gatePurple,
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
