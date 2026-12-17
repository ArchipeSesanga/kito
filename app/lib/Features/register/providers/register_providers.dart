import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/register/data/register_repository.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/helpers/sa_time.dart';

// Written by hand: Riverpod's code generator cannot read the row types that
// Drift generates (CachedChild, SyncInfoRow).

/// All the centre's children from the local database, every class,
/// sorted by class and then by name.
/// Updates by itself whenever the database changes.
final todayChildrenProvider = StreamProvider.autoDispose
    .family<List<CachedChild>, String>((ref, centreId) {
      final repository = ref.watch(registerRepositoryProvider);
      final now = ref.watch(clockProvider);
      return repository
          .watchChildren(centreId)
          .map(
            (rows) => [
              for (final child in rows)
                // Yesterday's "In" or "Gone home" says nothing about today
                if (child.lastEventAt case final at? when !sameSaDay(at, now()))
                  child.copyWith(
                    todayStatus: DayStatus.notHere,
                    lastEventAt: const Value(null),
                  )
                else
                  child,
            ],
          );
    });

/// When this phone last synced, or null if it never has.
final syncInfoProvider = StreamProvider.autoDispose<SyncInfoRow?>((ref) {
  return ref.watch(registerRepositoryProvider).watchSyncInfo();
});
