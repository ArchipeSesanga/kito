import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/outbox/outbox_items.dart';
import 'package:kito/core/outbox/outbox_repository.dart';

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
    final outbox = _ref.read(outboxRepositoryProvider);
    final dio = _ref.read(dioProvider);
    final items = await outbox.toUpload();

    // One at a time: the API refuses a whole list if one child in it is
    // wrong, which would block everything behind it
    for (final item in items) {
      try {
        final isRelease = item.kind == OutboxKind.release;
        // Sent as saved: the generated client expects some words ("CheckIn",
        // "Saved") as numbers
        final response = await dio.post<Object?>(
          isRelease ? '/api/v1/releases' : '/api/v1/attendance-events',
          data: [jsonDecode(item.payloadJson)],
          // Dio can't work this out for a list, and the API refuses the
          // request without it
          options: Options(contentType: Headers.jsonContentType),
        );
        final (:done, :alert) = _received(
          response.data,
          item.id,
          isRelease: isRelease,
        );
        if (done) await outbox.markSent(item, alert: alert);
      } on DioException catch (error) {
        final status = error.response?.statusCode;
        // No message text: it could hold children's details
        await outbox.markFailed(
          item,
          status == null ? 'No connection' : 'HTTP $status',
        );
        // No answer at all means no signal, so the rest would fail too
        if (status == null) return;
      }
    }
  }

  /// Has the API dealt with this item, so it can leave the outbox? And
  /// does a teacher need to look at it ("CodeAlreadyUsed" or
  /// "CodeWasCancelled")?
  ({bool done, String? alert}) _received(
    Object? body,
    String id, {
    required bool isRelease,
  }) {
    if (!isRelease) {
      final accepted =
          body is Map && ((body['accepted'] as List?)?.contains(id) ?? false);
      return (done: accepted, alert: null);
    }
    // Releases get one result each. Every outcome is final
    final result = (body as List?)?.cast<Map>().where((r) => r['id'] == id);
    if (result == null || result.isEmpty) return (done: false, alert: null);
    final alert = result.first['outcome'] == 'CodeAlreadyUsed'
        ? 'CodeAlreadyUsed'
        : result.first['codeWasCancelled'] == true
        ? 'CodeWasCancelled'
        : null;
    // The release id only: never names (POPIA)
    if (alert != null) debugPrint('Release $id needs attention: $alert');
    return (done: true, alert: alert);
  }
}
