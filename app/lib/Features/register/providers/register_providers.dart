import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/sa_time.dart';

// Written by hand: Riverpod's code generator cannot read the row types that
// Drift generates (CachedChild, SyncInfoRow).

/// The words the API and the local database use for a child's day.
abstract final class DayStatus {
  static const notHere = 'NotHere';
  static const isIn = 'In';
  static const goneHome = 'GoneHome';
}

/// All the centre's children from the local database, every class,
/// sorted by class and then by name.
/// Updates by itself whenever the database changes.
final todayChildrenProvider = StreamProvider.autoDispose
    .family<List<CachedChild>, String>((ref, centreId) {
      final db = ref.watch(appDatabaseProvider);
      final now = ref.watch(clockProvider);
      final query = db.select(db.children)
        ..where((c) => c.centreId.equals(centreId))
        ..orderBy([
          (c) => OrderingTerm(expression: c.className),
          (c) => OrderingTerm(expression: c.firstName),
          (c) => OrderingTerm(expression: c.lastName),
        ]);

      return query.watch().map(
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
  final db = ref.watch(appDatabaseProvider);
  return db.select(db.syncInfo).watchSingleOrNull();
});
