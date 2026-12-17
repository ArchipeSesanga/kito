import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'sync_repository.g.dart';

/// Downloads a centre, and saves it on this phone.
class SyncRepository {
  const new(this._dio, this._db);

  final Dio _dio;
  final AppDatabase _db;

  /// What the API has for a centre, for [save].
  Future<Map<String, dynamic>> download(String centreId) async {
    // Read by hand: the generated client expects the status as a number,
    // but the API sends a word ("In")
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/v1/centres/${Uri.encodeComponent(centreId)}/sync',
    );
    return response.data!;
  }

  /// Replaces the centre's children and the cancelled codes. All of it, or
  /// nothing.
  Future<void> save(
    String centreId,
    Map<String, dynamic> data, {
    required DateTime syncedAt,
  }) async {
    await _db.transaction(() async {
      final local = {
        for (final child in await (_db.select(
          _db.children,
        )..where((c) => c.centreId.equals(centreId))).get())
          child.id: child,
      };
      await (_db.delete(
        _db.children,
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

        await _db
            .into(_db.children)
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

      await _db.delete(_db.cancelledCodes).go();
      for (final id in (data['cancelledPickupCodeIds'] as List)) {
        await _db
            .into(_db.cancelledCodes)
            .insert(CancelledCodesCompanion.insert(codeId: id as String));
      }

      await _db
          .into(_db.syncInfo)
          .insertOnConflictUpdate(
            SyncInfoCompanion.insert(
              id: const Value(1), // always the same single row
              centreId: centreId,
              lastSyncedAt: syncedAt,
              serverTime: DateTime.parse(data['serverTime'] as String),
            ),
          );
    });
  }
}

@Riverpod(keepAlive: true)
SyncRepository syncRepository(Ref ref) =>
    SyncRepository(ref.watch(dioProvider), ref.watch(appDatabaseProvider));
