import 'package:flutter/material.dart';
import 'package:kito/core/theme/app_colors.dart';

/// The code to type in if the QR code can't be scanned.
class BackupCode extends StatelessWidget {
  const new({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text('Backup code', style: TextStyle(color: mutedColor)),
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
