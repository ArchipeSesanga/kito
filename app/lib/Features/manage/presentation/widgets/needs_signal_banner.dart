import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/core/app_colors.dart';

/// Shown on the Manage tab when the last call could not reach the API.
/// Manage never uses the outbox, so nothing can be done until there is signal.
class NeedsSignalBanner extends ConsumerWidget {
  const new({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(manageSignalProvider)) return const SizedBox.shrink();

    return Container(
      color: AppColors.mist,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: AppColors.danger),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'This needs signal',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.gatePurple),
            child: const Text('Try again'),
          ),
        ],
      ),
    );
  }
}
