import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// When the pickup code expires.
class ValidUntil extends StatelessWidget {
  const new({super.key, required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Text(
      t.pickupCode.validUntil(time: time),
      style: const TextStyle(
        color: deepPurple,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
