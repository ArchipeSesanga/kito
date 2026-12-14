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
import 'package:kito/core/sa_time.dart';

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
    final id = newId(); // made on the phone, so a retried upload is saved once

    // Both or neither: a used code must always have a release waiting
    final saved = await db.transaction(() async {
      final used = await (db.select(
        db.usedCodes,
      )..where((c) => c.codeId.equals(codeId))).getSingleOrNull();
      if (used != null) return false;

      await db
          .into(db.usedCodes)
          .insert(UsedCodesCompanion.insert(codeId: codeId, usedAt: now));
      await db
          .into(db.outboxItems)
          .insert(
            OutboxItemsCompanion.insert(
              id: id,
              kind: 'Release',
              childId: Value(childId),
              createdAt: now,
              payloadJson: jsonEncode(
                ReleaseDto(
                  id: id,
                  pickupCodeId: codeId,
                  releasedAt: now,
                  verifiedOffline: true, // the phone checks codes itself
                  idChecked: idChecked,
                  deviceId: deviceId,
                ).toJson(),
              ),
            ),
          );
      return true;
    });
    if (!saved) return false;

    // The child has left, so the register should say so too
    final child = await (db.select(
      db.children,
    )..where((c) => c.id.equals(childId))).getSingleOrNull();
    final at = child?.lastEventAt;
    if (child?.todayStatus == DayStatus.isIn &&
        at != null &&
        sameSaDay(at, now)) {
      await _ref.read(registerControllerProvider.notifier).checkOut(childId);
    }

    // Not awaited: the teacher shouldn't wait for the network
    _ref.read(outboxUploaderProvider).uploadPending();
    return true;
  }
}
