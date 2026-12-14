import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/db_providers.dart';

final outboxUploaderProvider = Provider<OutboxUploader>(OutboxUploader.new);

/// Sends the check-ins, check-outs and releases waiting in the outbox.
class OutboxUploader {
  OutboxUploader(this._ref);

  final Ref _ref;
  Future<void>? _running;
  bool _again = false;

  /// Never throws: what can't be sent stays in the outbox for next time.
  Future<void> uploadPending() {
    // Something added while uploading is picked up by one more round
    _again = true;
    return _running ??= _run().whenComplete(() => _running = null);
  }

  Future<void> _run() async {
    while (_again) {
      _again = false;
      try {
        await _sendAll();
      } catch (error) {
        debugPrint('Upload stopped: ${error.runtimeType}');
      }
    }
  }

  Future<void> _sendAll() async {
    final db = _ref.read(appDatabaseProvider);
    final dio = _ref.read(dioProvider);
    final items =
        await (db.select(db.outboxItems)
              ..where((i) => i.kind.isIn(['AttendanceEvent', 'Release']))
              ..orderBy([(i) => OrderingTerm(expression: i.createdAt)]))
            .get();

    // One at a time: the API refuses a whole list if one child in it is
    // wrong, which would block everything behind it
    for (final item in items) {
      final row = db.update(db.outboxItems)..where((i) => i.id.equals(item.id));
      try {
        final isRelease = item.kind == 'Release';
        // Sent as saved: the generated client expects some words ("CheckIn",
        // "Saved") as numbers
        final response = await dio.post<Object?>(
          isRelease ? '/api/v1/releases' : '/api/v1/attendance-events',
          data: [jsonDecode(item.payloadJson)],
        );
        if (_received(response.data, item.id, isRelease: isRelease)) {
          await (db.delete(
            db.outboxItems,
          )..where((i) => i.id.equals(item.id))).go();
        }
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        await row.write(
          OutboxItemsCompanion(
            attempts: Value(item.attempts + 1),
            // No message text: it could hold children's details
            lastError: Value(status == null ? 'No connection' : 'HTTP $status'),
          ),
        );
        // No answer at all means no signal, so the rest would fail too
        if (status == null) return;
      }
    }
  }

  /// True if the API has dealt with this item, so it can leave the outbox.
  bool _received(Object? body, String id, {required bool isRelease}) {
    if (!isRelease) {
      return body is Map &&
          ((body['accepted'] as List?)?.contains(id) ?? false);
    }
    // Releases get one result each. Every outcome is final
    final result = (body as List?)?.cast<Map>().where((r) => r['id'] == id);
    if (result == null || result.isEmpty) return false;
    if (result.first['outcome'] == 'CodeAlreadyUsed') {
      debugPrint('Release refused: the code was already used'); // no details
    }
    return true;
  }
}
