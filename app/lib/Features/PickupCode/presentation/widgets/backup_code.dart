import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// The code to type in if the QR code can't be scanned.
class BackupCode extends StatelessWidget {
  const new({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Column(
      children: [
        Text(
          t.pickupCode.backupCode,
          style: const TextStyle(color: mutedColor),
        ),
        SelectableText(
          code,
          style: const TextStyle(
            color: night,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 6,
          ),
        ),
      ],
    );
  }
}
