import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/Features/messages/data/message_repository.dart';
import 'package:kito/Features/messages/presentation/views/messages.dart';
import 'package:kito/Features/messages/presentation/widgets/messages_icon.dart';
import 'package:kito/Features/messages/providers/my_messages_provider.dart';
import 'package:kito/i18n/strings.g.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_messages.dart';
import '../../helpers/screen.dart';

void main() {
  late FakeMessages api;
  late ValueNotifier<bool> tabOpen;

  /// The badge, and the Messages tab, which can be hidden like a real tab.
  Future<void> pumpMessages(WidgetTester tester, {bool open = true}) async {
    usePhone(tester);
    tabOpen = ValueNotifier(open);
    addTearDown(tabOpen.dispose);
    final auth = FakeAuthServices(signedIn: true);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          authStateProvider.overrideWithValue(AsyncData(auth.currentUser)),
          messageRepositoryProvider.overrideWithValue(api),
        ],
        child: TranslationProvider(
          child: MaterialApp(
            home: Column(
              children: [
                const MessagesIcon(Icons.chat_bubble),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: tabOpen,
                    builder: (_, open, child) =>
                        TickerMode(enabled: open, child: child!),
                    child: const Messages(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  bool badgeShows(WidgetTester tester) =>
      tester.widget<Badge>(find.byType(Badge)).isLabelVisible;

  testWidgets('shows each message with its South African time', (tester) async {
    api = FakeMessages([message('m1', 'Closed on Friday')]);
    await pumpMessages(tester);

    expect(find.text('Kito'), findsOneWidget);
    expect(find.text('Closed on Friday'), findsOneWidget);
    expect(find.text('Mon 14 Dec, 11:05'), findsOneWidget);
  });

  testWidgets('the badge counts unread ones until the tab is opened', (
    tester,
  ) async {
    api = FakeMessages([
      message('m1', 'One'),
      message('m2', 'Two'),
      message('m3', 'Old', isRead: true),
    ]);
    await pumpMessages(tester, open: false);
    expect(badgeShows(tester), isTrue);
    expect(find.text('2'), findsOneWidget);
    expect(api.marked, isEmpty); // not seen yet

    tabOpen.value = true;
    await tester.pumpAndSettle();

    expect(api.marked, [
      ['m1', 'm2'],
    ]);
    expect(badgeShows(tester), isFalse);
  });

  testWidgets('a new message arrives without a restart', (tester) async {
    api = FakeMessages();
    await pumpMessages(tester);
    expect(find.text('No messages yet'), findsOneWidget);

    api.all = [message('m1', 'Hello')];
    await tester.pump(messagesRefreshEvery);
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
  });

  testWidgets('with no signal it says so, then loads once there is', (
    tester,
  ) async {
    api = FakeMessages([message('m1', 'Hello')])..offline = true;
    await pumpMessages(tester);
    expect(find.text("Can't connect to the server"), findsOneWidget);

    api.offline = false;
    await tester.pump(messagesRefreshEvery);
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
  });
}
