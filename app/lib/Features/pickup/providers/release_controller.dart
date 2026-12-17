import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/Features/register/providers/outbox_uploader.dart';
import 'package:kito/Features/register/providers/register_controller.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/api/generated/releases/models/release_dto.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/core/helpers/sa_time.dart';

final releaseControllerProvider = Provider<ReleaseController>(
  ReleaseController.new,
);

/// Records that a child was handed over with a pickup code. Saved on the phone
/// first, so it works without signal, and uploaded from the outbox.
class ReleaseController {
  ReleaseController(this._ref);

  final Ref _ref;

  /// False if this code was already used on this phone.
  Future<bool> confirm({
    required String codeId,
    required String childId,
    required bool idChecked,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final deviceId = await _ref.read(deviceIdProvider.future);
    final now = _ref.read(clockProvider)().toUtc();
    // Made on the phone, so a retried upload is saved once
    final releaseId = newId();
    final checkOutId = newId();

    // All four, or none: the code is used, the child has gone home, and
    // both uploads are waiting. If any step fails, nothing is saved.
    final saved = await db.transaction(() async {
      // 1. Used on this phone already? Then nothing happens
      final used = await (db.select(
        db.usedCodes,
      )..where((c) => c.codeId.equals(codeId))).getSingleOrNull();
      if (used != null) return false;
      await db
          .into(db.usedCodes)
          .insert(UsedCodesCompanion.insert(codeId: codeId, usedAt: now));

      // 2. The register shows the child has gone home. If the child is not
      // on this phone yet, there is no row to change: the next sync adds it.
      await (db.update(db.children)..where((c) => c.id.equals(childId))).write(
        ChildrenCompanion(
          todayStatus: const Value(DayStatus.goneHome),
          lastEventAt: Value(now),
        ),
      );

      // 3. The release, for the API
      await db
          .into(db.outboxItems)
          .insert(
            OutboxItemsCompanion.insert(
              id: releaseId,
              kind: 'Release',
              childId: Value(childId),
              createdAt: now,
              payloadJson: jsonEncode(
                ReleaseDto(
                  id: releaseId,
                  pickupCodeId: codeId,
                  releasedAt: now,
                  verifiedOffline: true, // the phone checks codes itself
                  idChecked: idChecked,
                  deviceId: deviceId,
                ).toJson(),
              ),
            ),
          );

      // 4. And the check-out it means
      await db
          .into(db.outboxItems)
          .insert(
            attendanceOutboxItem(
              id: checkOutId,
              childId: childId,
              type: 'CheckOut',
              at: now,
              deviceId: deviceId,
            ),
          );
      return true;
    });
    if (!saved) return false;

    // Not awaited: the teacher shouldn't wait for the network
    _ref.read(outboxUploaderProvider).uploadPending();
    return true;
  }
}
