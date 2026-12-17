import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/i18n/strings.g.dart';

/// After this long without a sync the phone counts as offline. It matches the
/// 2 hour rule for pickup codes (docs/decisions/0004).
const staleAfter = Duration(hours: 2);

/// "Synced 14:02" or "Offline · last synced 14:02".
class SyncBadge extends ConsumerWidget {
  const new({super.key, required this.centreId});

  final String? centreId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    // Without a centre there is nothing to look up
    final info = centreId == null ? null : ref.watch(syncInfoProvider).value;
    final last = info?.centreId == centreId ? info?.lastSyncedAt : null;
    final failed = ref.watch(syncControllerProvider);
    final now = ref.watch(clockProvider)();

    final offline =
        failed || (last != null && now.difference(last) > staleAfter);
    final text = switch ((offline, last)) {
      (false, null) => t.register.notSynced,
      (true, null) => t.register.offlineNotSynced,
      (false, final at?) => t.register.syncedAt(time: saClock(at)),
      (true, final at?) => t.register.offlineSyncedAt(time: saClock(at)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: mist,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: offline ? dangerColor : mutedColor,
          fontSize: 13,
        ),
      ),
    );
  }
}
