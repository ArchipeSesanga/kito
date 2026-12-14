import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// The rounded, lightly tinted box around each section of the Account screen.
class AccountCard extends StatelessWidget {
  const new({super.key, this.title, required this.children});

  /// Shown in bold at the top. Leave out for a card with no heading.
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // Material, not Container, so taps inside still show their ripple
    return Material(
      color: AppColors.mist,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title case final text?)
              Semantics(
                header: true,
                child: Text(
                  text,
                  style: const TextStyle(
                    color: AppColors.night,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ...children,
          ],
        ),
      ),
    );
  }
}
