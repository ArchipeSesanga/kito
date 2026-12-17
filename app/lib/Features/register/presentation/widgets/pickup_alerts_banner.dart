import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/register/data/register_repository.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/i18n/strings.g.dart';

/// Shown on the Register when an uploaded release was flagged by the API.
/// The release is kept: the child has already left. Staff should follow up.
class PickupAlertsBanner extends ConsumerWidget {
  const new({super.key, required this.children});

  /// The register's children, to show names. Names are never stored with
  /// the alert itself.
  final List<CachedChild> children;

  static String reasonText(String reason) => switch (reason) {
    'CodeAlreadyUsed' => t.register.alertAlreadyUsed,
    'CodeWasCancelled' => t.register.alertCancelled,
    _ => t.register.alertOther,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final alerts = ref.watch(pickupAlertsProvider).value ?? const [];
    if (alerts.isEmpty) return const SizedBox.shrink();
    final names = {
      for (final c in children) c.id: '${c.firstName} ${c.lastName}',
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: mist,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: dangerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: dangerColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t.register.alertTitle,
                  style: const TextStyle(
                    color: dangerColor,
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
              title: Text(names[alert.childId] ?? t.register.alertUnknownChild),
              subtitle: Text(reasonText(alert.reason)),
              trailing: TextButton(
                onPressed: () => ref
                    .read(registerRepositoryProvider)
                    .dismissAlert(alert.releaseId),
                style: TextButton.styleFrom(foregroundColor: gatePurple),
                child: Text(t.register.dismiss),
              ),
            ),
        ],
      ),
    );
  }
}
