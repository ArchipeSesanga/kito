import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';

// Written by hand: Riverpod's code generator cannot read the row types that
// Drift generates.

/// Pickups the API flagged, newest first. Updates by itself.
final pickupAlertsProvider = StreamProvider.autoDispose<List<PickupAlert>>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.pickupAlerts)
    ..orderBy([(a) => OrderingTerm.desc(a.createdAt)]);
  return query.watch();
});

/// Removes one alert after the teacher has seen it.
Future<void> dismissPickupAlert(AppDatabase db, String releaseId) => (db.delete(
  db.pickupAlerts,
)..where((a) => a.releaseId.equals(releaseId))).go();
