import 'package:dio/dio.dart';
import 'package:kito/Features/messages/data/message_repository.dart';
import 'package:kito/api/generated/api_client.dart';

MyMessage message(String id, String text, {bool isRead = false}) => MyMessage(
  id: id,
  text: text,
  sentAt: DateTime.utc(2026, 12, 14, 9, 5),
  isRead: isRead,
);

/// Stands in for the API, and remembers what was marked as read.
class FakeMessages implements MessageRepository {
  FakeMessages([List<MyMessage> all = const []]) : all = [...all];

  List<MyMessage> all;
  final marked = <List<String>>[];

  /// Set to fail as if there were no signal.
  bool offline = false;

  void _reach() {
    if (offline) {
      throw DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      );
    }
  }

  @override
  Future<List<MyMessage>> mine() async {
    _reach();
    return [...all];
  }

  @override
  Future<void> markRead(List<String> ids) async {
    marked.add(ids);
    _reach();
    all = [
      for (final m in all)
        ids.contains(m.id) ? message(m.id, m.text, isRead: true) : m,
    ];
  }
}
