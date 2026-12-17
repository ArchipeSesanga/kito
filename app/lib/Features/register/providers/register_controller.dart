import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kito/Features/register/providers/outbox_uploader.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/device_id.dart';
import 'package:kito/core/helpers/ids.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'register_controller.g.dart';

/// Records arrivals and departures.
/// Each tap updates the child on the phone AND adds an outbox item,
/// in one transaction, then tries to upload.
@Riverpod(keepAlive: true)
class RegisterController extends _$RegisterController {
  @override
  void build() {}

  Future<void> checkIn(String childId) =>
      _record(childId, type: 'CheckIn', newStatus: DayStatus.isIn);

  Future<void> checkOut(String childId) =>
      _record(childId, type: 'CheckOut', newStatus: DayStatus.goneHome);

  Future<void> _record(
    String childId, {
    required String type, // what the API expects: CheckIn / CheckOut
    required String newStatus, // what the phone shows: In / GoneHome
  }) async {
    final db = ref.read(appDatabaseProvider);
    final deviceId = await ref.read(deviceIdProvider.future);
    final now = ref.read(clockProvider)().toUtc();
    final id = newId(); // made on the phone, so a retried upload is saved once

    // Both changes together: the screen and the outbox can never disagree
    await db.transaction(() async {
      await (db.update(db.children)..where((c) => c.id.equals(childId))).write(
        ChildrenCompanion(
          todayStatus: Value(newStatus),
          lastEventAt: Value(now),
        ),
      );

      await db
          .into(db.outboxItems)
          .insert(
            attendanceOutboxItem(
              id: id,
              childId: childId,
              type: type,
              at: now,
              deviceId: deviceId,
            ),
          );
    });

    // Try to upload now. If there's no signal, it stays in the outbox for later.
    // Not awaited on purpose: the teacher shouldn't wait for the network.
    ref.read(outboxUploaderProvider).uploadPending();
  }
}

/// A check-in or check-out waiting in the outbox, as the API expects it.
/// Also used by a release, which checks the child out.
OutboxItemsCompanion attendanceOutboxItem({
  required String id,
  required String childId,
  required String type, // CheckIn | CheckOut
  required DateTime at, // UTC
  required String deviceId,
}) => OutboxItemsCompanion.insert(
  id: id,
  kind: 'AttendanceEvent',
  childId: Value(childId),
  createdAt: at,
  payloadJson: jsonEncode({
    'id': id,
    'childId': childId,
    'type': type,
    'occurredAt': at.toIso8601String(),
    'deviceId': deviceId,
  }),
);
