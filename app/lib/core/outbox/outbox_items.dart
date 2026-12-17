import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:kito/core/db/app_database.dart';

/// What an outbox item can be. These words are saved on people's phones, so
/// changing one would strand the items already waiting.
abstract final class OutboxKind {
  static const attendance = 'AttendanceEvent';
  static const release = 'Release';

  /// "The picture online is not the one on this phone". Sent by
  /// my_picture_provider.dart, not by the OutboxUploader.
  static const profilePicture = 'ProfilePicture';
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
  kind: OutboxKind.attendance,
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
