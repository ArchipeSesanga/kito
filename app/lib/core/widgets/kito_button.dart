import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// The main Kito button: full width, purple with white text by default.
class KitoButton extends StatelessWidget {
  const new({
    super.key,
    required this.label,
    required this.onPressed,
    this.backgroundColor = AppColors.gatePurple,
    this.foregroundColor = AppColors.white,
  });

  final String label;

  /// Pass null to disable the button.
  final VoidCallback? onPressed;

  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: const Size.fromHeight(52),
      ),
      child: Text(label),
    );
  }
}
