import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/core/app_colors.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';

/// Shown on the Register when an uploaded release was flagged by the API.
/// The release is kept: the child has already left. Staff should follow up.
class PickupAlertsBanner extends ConsumerWidget {
  const new({super.key, required this.children});

  /// The register's children, to show names. Names are never stored with
  /// the alert itself.
  final List<CachedChild> children;

  static String reasonText(String reason) => switch (reason) {
    'CodeAlreadyUsed' => 'Another phone had already used this code.',
    'CodeWasCancelled' => 'The parent had cancelled this code.',
    _ => 'The crèche should check this pickup.',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alerts = ref.watch(pickupAlertsProvider).value ?? const [];
    if (alerts.isEmpty) return const SizedBox.shrink();
    final names = {
      for (final c in children) c.id: '${c.firstName} ${c.lastName}',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.mist,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.danger),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: AppColors.danger),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'A pickup needs attention',
                  style: TextStyle(
                    color: AppColors.danger,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          for (final alert in alerts)
            ListTile(
              key: ValueKey(alert.releaseId),
              contentPadding: EdgeInsets.zero,
              title: Text(names[alert.childId] ?? 'A child not on this phone'),
              subtitle: Text(reasonText(alert.reason)),
              trailing: TextButton(
                onPressed: () => dismissPickupAlert(
                  ref.read(appDatabaseProvider),
                  alert.releaseId,
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.gatePurple,
                ),
                child: const Text('Dismiss'),
              ),
            ),
        ],
      ),
    );
  }
}
