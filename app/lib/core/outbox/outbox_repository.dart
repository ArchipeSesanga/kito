import 'package:drift/drift.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/outbox/outbox_items.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'outbox_repository.g.dart';

/// Reads and ticks off what is waiting on the phone to be uploaded.
/// Items are added by the features, together with the change they are about.
class OutboxRepository {
  const new(this._db);

  final AppDatabase _db;

  /// The check-ins, check-outs and releases waiting, in the order to send them.
  Future<List<OutboxItem>> toUpload() =>
      (_db.select(_db.outboxItems)
            ..where(
              (i) => i.kind.isIn([OutboxKind.attendance, OutboxKind.release]),
            )
            // Releases first, so the API knows about a pickup before the
            // check-out it caused. Then oldest first.
            ..orderBy([
              (i) => OrderingTerm(
                expression: i.kind.equals(OutboxKind.release),
                mode: OrderingMode.desc,
              ),
              (i) => OrderingTerm(expression: i.createdAt),
            ]))
          .get();

  /// The API has dealt with [item], so it leaves the outbox. [alert] is why a
  /// teacher needs to look at it, if they do.
  Future<void> markSent(OutboxItem item, {String? alert}) =>
      // Both or neither: a flagged release is never lost
      _db.transaction(() async {
        if (alert != null && item.childId != null) {
          await _db
              .into(_db.pickupAlerts)
              .insertOnConflictUpdate(
                PickupAlertsCompanion.insert(
                  releaseId: item.id,
                  childId: item.childId!,
                  reason: alert,
                  createdAt: DateTime.now().toUtc(),
                ),
              );
        }
        await (_db.delete(
          _db.outboxItems,
        )..where((i) => i.id.equals(item.id))).go();
      });

  /// [item] stays for next time. [error] must not hold children's details.
  Future<void> markFailed(OutboxItem item, String error) =>
      (_db.update(_db.outboxItems)..where((i) => i.id.equals(item.id))).write(
        OutboxItemsCompanion(
          attempts: Value(item.attempts + 1),
          lastError: Value(error),
        ),
      );

  /// How many children have something waiting. Children, not items: one pickup
  /// puts two items in the outbox.
  Future<int> childrenWaiting() async {
    final items = await (_db.select(
      _db.outboxItems,
    )..where((i) => i.kind.isNotValue(OutboxKind.profilePicture))).get();
    return {for (final item in items) item.childId}.length;
  }
}

@Riverpod(keepAlive: true)
OutboxRepository outboxRepository(Ref ref) =>
    OutboxRepository(ref.watch(appDatabaseProvider));
