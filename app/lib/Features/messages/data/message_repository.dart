import 'package:dio/dio.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'message_repository.g.dart';

/// The calls behind the Messages tab. An interface, so tests can use a fake.
abstract interface class MessageRepository {
  /// Newest first.
  Future<List<MyMessage>> mine();
  Future<void> markRead(List<String> ids);
}

class ApiMessageRepository implements MessageRepository {
  ApiMessageRepository(this._dio);
  final Dio _dio;

  MessagesClient get _api => ApiClient(_dio).messages;

  @override
  Future<List<MyMessage>> mine() => _api.getApiV1Messages();

  @override
  Future<void> markRead(List<String> ids) =>
      _api.postApiV1MessagesRead(body: ReadMessagesRequest(ids: ids));
}

@Riverpod(keepAlive: true)
MessageRepository messageRepository(Ref ref) =>
    ApiMessageRepository(ref.watch(dioProvider));
