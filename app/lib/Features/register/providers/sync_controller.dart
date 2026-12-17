import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:kito/Features/register/providers/outbox_uploader.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_controller.g.dart';

/// Downloads a centre into the local database.
/// The state is true when the last attempt failed.
@Riverpod(keepAlive: true)
class SyncController extends _$SyncController {
  Future<void>? _running;

  @override
  bool build() => false;

  /// Never throws. Calling it while a sync is running waits for that one.
  Future<void> sync(String centreId) =>
      _running ??= _sync(centreId).whenComplete(() => _running = null);

  Future<void> _sync(String centreId) async {
    // Taken before the download: after a log out this database is closed,
    // so a late answer cannot be written into the next one
    final db = ref.read(appDatabaseProvider);
    final now = ref.read(clockProvider);

    // Send what is waiting first, so the download already includes it
    await ref.read(outboxUploaderProvider).uploadPending();

    try {
      // Read by hand: the generated client expects the status as a number,
      // but the API sends a word ("In")
      final response = await ref
          .read(dioProvider)
          .get<Map<String, dynamic>>(
            '/api/v1/centres/${Uri.encodeComponent(centreId)}/sync',
          );
      final data = response.data!;
      final syncedAt = now();

      await db.transaction(() async {
        final local = {
          for (final child in await (db.select(
            db.children,
          )..where((c) => c.centreId.equals(centreId))).get())
            child.id: child,
        };
        await (db.delete(
          db.children,
        )..where((c) => c.centreId.equals(centreId))).go();

        for (final json in (data['children'] as List).cast<Map>()) {
          var status = json['todayStatus'] as String;
          var lastEventAt = DateTime.tryParse(
            json['lastEventAt'] as String? ?? '',
          );

          // A check-in still waiting in the outbox is newer than what the
          // server knows, so today's newer local record wins
          final mine = local[json['id']];
          final mineAt = mine?.lastEventAt;
          if (mineAt != null &&
              sameSaDay(mineAt, syncedAt) &&
              (lastEventAt == null || mineAt.isAfter(lastEventAt))) {
            status = mine!.todayStatus;
            lastEventAt = mineAt;
          }

          await db
              .into(db.children)
              .insertOnConflictUpdate(
                ChildrenCompanion.insert(
                  id: json['id'] as String,
                  centreId: centreId,
                  firstName: json['firstName'] as String,
                  lastName: json['lastName'] as String,
                  classGroupId: json['classGroupId'] as String,
                  className: json['className'] as String,
                  todayStatus: status,
                  lastEventAt: Value(lastEventAt),
                ),
              );
        }

        await db.delete(db.cancelledCodes).go();
        for (final id in (data['cancelledPickupCodeIds'] as List)) {
          await db
              .into(db.cancelledCodes)
              .insert(CancelledCodesCompanion.insert(codeId: id as String));
        }

        await db
            .into(db.syncInfo)
            .insertOnConflictUpdate(
              SyncInfoCompanion.insert(
                id: const Value(1), // always the same single row
                centreId: centreId,
                lastSyncedAt: syncedAt,
                serverTime: DateTime.parse(data['serverTime'] as String),
              ),
            );
      });
      state = false;
    } catch (error) {
      // The type only: the message could hold children's details
      debugPrint('Sync failed for centre $centreId: ${error.runtimeType}');
      state = true;
    }
  }
}
