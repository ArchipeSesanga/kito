import 'dart:async';

import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/messages/data/message_repository.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'my_messages_provider.g.dart';

/// How often the app asks the API for new messages.
const messagesRefreshEvery = Duration(seconds: 30);

/// The messages Kito sent me, newest first. Loads again by itself while
/// something shows it. The badge in the bottom bar always does.
@riverpod
Future<List<MyMessage>> myMessages(Ref ref) async {
  final timer = Timer(messagesRefreshEvery, ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  final repository = ref.watch(messageRepositoryProvider);
  final user = await ref.watch(authStateProvider.future); // reloads per user
  if (user == null) return [];
  return repository.mine();
}

/// For the badge. 0 while the messages have not loaded.
@riverpod
int unreadMessages(Ref ref) =>
    (ref.watch(myMessagesProvider).value ?? const [])
        .where((m) => !m.isRead)
        .length;
