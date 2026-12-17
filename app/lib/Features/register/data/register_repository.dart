import 'package:drift/drift.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/outbox/outbox_items.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'register_repository.g.dart';

/// The register as it is saved on this phone.
class RegisterRepository {
  const new(this._db);

  final AppDatabase _db;

  /// All the centre's children, sorted by class and then by name.
  Stream<List<CachedChild>> watchChildren(String centreId) =>
      (_db.select(_db.children)
            ..where((c) => c.centreId.equals(centreId))
            ..orderBy([
              (c) => OrderingTerm(expression: c.className),
              (c) => OrderingTerm(expression: c.firstName),
              (c) => OrderingTerm(expression: c.lastName),
            ]))
          .watch();

  /// When this phone last synced, or null if it never has.
  Stream<SyncInfoRow?> watchSyncInfo() =>
      _db.select(_db.syncInfo).watchSingleOrNull();

  /// Pickups the API flagged, newest first.
  Stream<List<PickupAlert>> watchAlerts() => (_db.select(
    _db.pickupAlerts,
  )..orderBy([(a) => OrderingTerm.desc(a.createdAt)])).watch();

  /// Removes one alert after the teacher has seen it.
  Future<void> dismissAlert(String releaseId) => (_db.delete(
    _db.pickupAlerts,
  )..where((a) => a.releaseId.equals(releaseId))).go();

  /// Saves an arrival or departure, and puts it in the outbox.
  Future<void> record({
    required String id,
    required String childId,
    required String type, // what the API expects: CheckIn / CheckOut
    required String newStatus, // what the phone shows: In / GoneHome
    required DateTime at, // UTC
    required String deviceId,
  }) =>
      // Both changes together: the screen and the outbox can never disagree
      _db.transaction(() async {
        await (_db.update(
          _db.children,
        )..where((c) => c.id.equals(childId))).write(
          ChildrenCompanion(
            todayStatus: Value(newStatus),
            lastEventAt: Value(at),
          ),
        );

        await _db
            .into(_db.outboxItems)
            .insert(
              attendanceOutboxItem(
                id: id,
                childId: childId,
                type: type,
                at: at,
                deviceId: deviceId,
              ),
            );
      });
}

@Riverpod(keepAlive: true)
RegisterRepository registerRepository(Ref ref) =>
    RegisterRepository(ref.watch(appDatabaseProvider));
