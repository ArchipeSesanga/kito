import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kito/core/api/api_error.dart';
import 'package:kito/Features/messages/data/message_repository.dart';
import 'package:kito/Features/messages/presentation/widgets/message_card.dart';
import 'package:kito/Features/messages/providers/my_messages_provider.dart';
import 'package:kito/api/generated/api_client.dart';
import 'package:kito/core/theme/app_colors.dart';
import 'package:kito/core/widgets/kito_app_bar.dart';
import 'package:kito/i18n/strings.g.dart';

/// Messages from Kito to me. There is no answering yet.
class Messages extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<Messages> createState() => _MessagesState();
}

class _MessagesState extends ConsumerState<Messages> {
  /// Already reported as read, so each is sent only once.
  final _reported = <String>{};

  /// Seeing the list counts as reading it.
  Future<void> _markRead(List<String> ids) async {
    _reported.addAll(ids);
    try {
      await ref.read(messageRepositoryProvider).markRead(ids);
      if (mounted) ref.invalidate(myMessagesProvider); // clears the badge
    } catch (_) {
      _reported.removeAll(ids); // tried again at the next refresh
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(myMessagesProvider);
    final messages = state.value;

    // Only while this tab is the one showing
    if (messages != null && TickerMode.valuesOf(context).enabled) {
      final unread = [
        for (final m in messages)
          if (!m.isRead && !_reported.contains(m.id)) m.id,
      ];
      // After this build: providers must not change while it runs
      if (unread.isNotEmpty) {
        Future.microtask(() {
          if (mounted) _markRead(unread);
        });
      }
    }

    return Scaffold(
      backgroundColor: night,
      appBar: const KitoAppBar(),
      body: messages == null && !state.hasError
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              color: gatePurple,
              backgroundColor: white,
              onRefresh: () async {
                ref.invalidate(myMessagesProvider);
                try {
                  await ref.read(myMessagesProvider.future);
                } catch (_) {
                  // The screen says what went wrong
                }
              },
              child: _list(messages, state.error),
            ),
    );
  }

  Widget _list(List<MyMessage>? messages, Object? error) {
    final t = context.t;
    final String? note;
    if (messages == null) {
      note = isNoSignal(error!)
          ? t.common.cantConnect
          : t.messages.couldNotLoad;
    } else {
      note = messages.isEmpty ? t.messages.none : null;
    }
    return ListView(
      // So pull to refresh works even when the list is short
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      children: [
        if (note != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Text(
              note,
              textAlign: TextAlign.center,
              style: const TextStyle(color: white),
            ),
          ),
        for (final message in messages ?? const <MyMessage>[])
          Padding(
            key: ValueKey(message.id),
            padding: const EdgeInsets.only(bottom: 12),
            child: MessageCard(message: message),
          ),
      ],
    );
  }
}
