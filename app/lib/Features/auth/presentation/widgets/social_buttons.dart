import 'package:flutter/material.dart';
import 'package:kito/core/app_colors.dart';

/// The "or" divider with the Google and Apple buttons.
class SocialButtons extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 20),
          child: Row(
            children: [
              Expanded(child: Divider(color: AppColors.line)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text('or', style: TextStyle(color: AppColors.white)),
              ),
              Expanded(child: Divider(color: AppColors.line)),
            ],
          ),
        ),
        OutlinedButton.icon(
          onPressed: () {
            // TODO: log in with Google
          },
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.white,
            foregroundColor: AppColors.night,
            side: const BorderSide(color: AppColors.line),
            minimumSize: const Size.fromHeight(52),
          ),
          icon: Image.asset('assets/google/google_g.png', height: 22),
          label: const Text('Continue with Google'),
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: () {
            // TODO: log in with Apple
          },
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: AppColors.white,
            side: BorderSide.none,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(Icons.apple, size: 26),
          label: const Text('Continue with Apple'),
        ),
      ],
    );
  }
}
