import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/manage/providers/manage_providers.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/i18n/strings.g.dart';

/// Shown on the Manage tab when the last call could not reach the API.
/// Manage never uses the outbox, so nothing can be done until there is signal.
class NeedsSignalBanner extends ConsumerWidget {
  const new({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    if (ref.watch(manageSignalProvider)) return const SizedBox.shrink();

    return Container(
      color: mist,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, color: dangerColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              t.common.needsSignal,
              style: const TextStyle(
                color: dangerColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: gatePurple),
            child: Text(t.common.tryAgain),
          ),
        ],
      ),
    );
  }
}
