import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kito/Features/pickup/domain/pickup_records.dart';
import 'package:kito/api/generated/releases/models/release_dto.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/core/outbox/outbox_items.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pickup_repository.g.dart';

/// What this phone has saved about pickups.
class PickupRepository implements PickupRecords {
  const new(this._db);

  final AppDatabase _db;

  @override
  Future<({String centreId, DateTime at})?> lastSync() async {
    final sync = await _db.select(_db.syncInfo).getSingleOrNull();
    return sync == null
        ? null
        : (centreId: sync.centreId, at: sync.lastSyncedAt);
  }

  @override
  Future<bool> isCancelled(String codeId) async =>
      await (_db.select(
        _db.cancelledCodes,
      )..where((c) => c.codeId.equals(codeId))).getSingleOrNull() !=
      null;

  @override
  Future<bool> isUsed(String codeId) async =>
      await (_db.select(
        _db.usedCodes,
      )..where((c) => c.codeId.equals(codeId))).getSingleOrNull() !=
      null;

  @override
  Future<String?> childName(String childId) async {
    final child = await (_db.select(
      _db.children,
    )..where((c) => c.id.equals(childId))).getSingleOrNull();
    return child == null ? null : '${child.firstName} ${child.lastName}';
  }

  /// Saves that a child was handed over, and puts it in the outbox.
  /// False if this code was already used on this phone.
  Future<bool> release({
    required String codeId,
    required String childId,
    required bool idChecked,
    required DateTime at, // UTC
    required String deviceId,
  }) {
    // Made on the phone, so a retried upload is saved once
    final releaseId = newId();
    final checkOutId = newId();

    // All four, or none: the code is used, the child has gone home, and
    // both uploads are waiting. If any step fails, nothing is saved.
    return _db.transaction(() async {
      // 1. Used on this phone already? Then nothing happens
      if (await isUsed(codeId)) return false;
      await _db
          .into(_db.usedCodes)
          .insert(UsedCodesCompanion.insert(codeId: codeId, usedAt: at));

      // 2. The register shows the child has gone home. If the child is not
      // on this phone yet, there is no row to change: the next sync adds it.
      await (_db.update(
        _db.children,
      )..where((c) => c.id.equals(childId))).write(
        ChildrenCompanion(
          todayStatus: const Value(DayStatus.goneHome),
          lastEventAt: Value(at),
        ),
      );

      // 3. The release, for the API
      await _db
          .into(_db.outboxItems)
          .insert(
            OutboxItemsCompanion.insert(
              id: releaseId,
              kind: OutboxKind.release,
              childId: Value(childId),
              createdAt: at,
              payloadJson: jsonEncode(
                ReleaseDto(
                  id: releaseId,
                  pickupCodeId: codeId,
                  releasedAt: at,
                  verifiedOffline: true, // the phone checks codes itself
                  idChecked: idChecked,
                  deviceId: deviceId,
                ).toJson(),
              ),
            ),
          );

      // 4. And the check-out it means
      await _db
          .into(_db.outboxItems)
          .insert(
            attendanceOutboxItem(
              id: checkOutId,
              childId: childId,
              type: 'CheckOut',
              at: at,
              deviceId: deviceId,
            ),
          );
      return true;
    });
  }
}

@Riverpod(keepAlive: true)
PickupRepository pickupRepository(Ref ref) =>
    PickupRepository(ref.watch(appDatabaseProvider));
