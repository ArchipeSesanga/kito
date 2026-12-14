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
    this.isLoading = false,
  });

  final String label;

  /// Pass null to disable the button.
  final VoidCallback? onPressed;

  final Color backgroundColor;
  final Color foregroundColor;

  /// Shows a spinner instead of the label and ignores taps.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        // Stays in colour while loading, instead of turning grey
        disabledBackgroundColor: isLoading ? backgroundColor : null,
        minimumSize: const Size.fromHeight(52),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: foregroundColor,
                // Read out by screen readers
                semanticsLabel: '$label in progress',
              ),
            )
          : Text(label),
    );
  }
}
