import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/register/presentation/views/register.dart';
import 'package:kito/Features/register/providers/pickup_alerts_provider.dart';
import 'package:kito/Features/register/providers/register_providers.dart';
import 'package:kito/Features/register/providers/sync_controller.dart';
import 'package:kito/core/db/app_database.dart';
import 'package:kito/core/db/day_status.dart';
import 'package:kito/core/helpers/sa_time.dart';
import 'package:kito/i18n/strings.g.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/fake_view.dart';
import '../../helpers/screen.dart';

void main() {
  // 14:30 in South Africa
  final now = DateTime.utc(2026, 12, 14, 12, 30);
  late FakeSync sync;

  Future<void> pumpRegister(
    WidgetTester tester, {
    List<CachedChild> children = const [],
    List<PickupAlert> alerts = const [],
    DateTime? lastSyncedAt,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    sync = FakeSync();
    usePhone(tester, size: size);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activeViewControllerProvider.overrideWith(
            () => FixedView((centreId: 'c1', role: ViewRole.practitioner)),
          ),
          todayChildrenProvider.overrideWith(
            (ref, _) => Stream.value(children),
          ),
          pickupAlertsProvider.overrideWith((ref) => Stream.value(alerts)),
          syncInfoProvider.overrideWith(
            (ref) => Stream.value(
              lastSyncedAt == null
                  ? null
                  : SyncInfoRow(
                      id: 1,
                      centreId: 'c1',
                      lastSyncedAt: lastSyncedAt,
                      serverTime: lastSyncedAt,
                    ),
            ),
          ),
          syncControllerProvider.overrideWith(() => sync),
          clockProvider.overrideWithValue(() => now),
        ],
        child: TranslationProvider(child: const MaterialApp(home: Register())),
      ),
    );
    await tester.pumpAndSettle();
  }

  final three = [
    child('1', 'Amo', DayStatus.notHere),
    child('2', 'Bongi', DayStatus.isIn, DateTime.utc(2026, 12, 14, 5, 45)),
    child('3', 'Cara', DayStatus.goneHome, DateTime.utc(2026, 12, 14, 11)),
  ];

  testWidgets('each child gets the button for their status', (tester) async {
    await pumpRegister(tester, children: three);

    Finder inRow(String name, String text) => find.descendant(
      of: find.ancestor(of: find.text(name), matching: find.byType(Row)),
      matching: find.text(text),
    );

    expect(inRow('Amo Test', 'Check in'), findsOneWidget);
    expect(inRow('Amo Test', 'Not here yet'), findsOneWidget);
    expect(inRow('Bongi Test', 'Check out'), findsOneWidget);
    expect(inRow('Bongi Test', 'In since 07:45'), findsOneWidget);
    expect(inRow('Cara Test', 'Gone home'), findsOneWidget);
    expect(inRow('Cara Test', 'Left at 13:00'), findsOneWidget);
    expect(find.text('Sunflowers · Mon 14 Dec'), findsOneWidget);
  });

  testWidgets('the chips filter the list without moving', (tester) async {
    await pumpRegister(tester, children: three);
    final chips = find.byType(FilterChip);
    List<Rect> places() => [
      for (var i = 0; i < 3; i++) tester.getRect(chips.at(i)),
    ];
    final before = places();
    Future<void> tapChip(String label) async {
      await tester.tap(find.widgetWithText(FilterChip, label));
      await tester.pumpAndSettle();
    }

    await tapChip('Not here yet (1)');
    expect(find.text('Amo Test'), findsOneWidget);
    expect(find.text('Bongi Test'), findsNothing);
    expect(places(), before);

    // A second chip adds to the first
    await tapChip('In (1)');
    expect(find.text('Bongi Test'), findsOneWidget);
    expect(find.text('Cara Test'), findsNothing);
    expect(places(), before);

    // Switching both off shows everyone again
    await tapChip('Not here yet (1)');
    await tapChip('In (1)');
    expect(find.text('Cara Test'), findsOneWidget);
  });

  testWidgets('with more than one class, each class gets a heading', (
    tester,
  ) async {
    CachedChild inClass(String id, String name, String className) =>
        child(id, name, DayStatus.notHere).copyWith(className: className);
    await pumpRegister(
      tester,
      children: [
        inClass('k1', 'Bongi', 'Butterflies'),
        inClass('k2', 'Amo', 'Sunflowers'),
      ],
    );

    expect(find.text('Butterflies'), findsOneWidget);
    expect(find.text('Sunflowers'), findsOneWidget);
    expect(find.textContaining('All classes'), findsOneWidget);
    // Butterflies first, with its child under it
    expect(
      tester.getTopLeft(find.text('Butterflies')).dy,
      lessThan(tester.getTopLeft(find.textContaining('Bongi')).dy),
    );
    expect(
      tester.getTopLeft(find.textContaining('Bongi')).dy,
      lessThan(tester.getTopLeft(find.text('Sunflowers')).dy),
    );
  });

  testWidgets('a flagged pickup shows a warning with the child and reason', (
    tester,
  ) async {
    await pumpRegister(
      tester,
      children: [child('k1', 'Amo', DayStatus.goneHome, now)],
      alerts: [
        PickupAlert(
          releaseId: 'r1',
          childId: 'k1',
          reason: 'CodeAlreadyUsed',
          createdAt: now,
        ),
      ],
    );

    expect(find.text('A pickup needs attention'), findsOneWidget);
    expect(find.text('Amo Test'), findsWidgets);
    expect(
      find.text('Another phone had already used this code.'),
      findsOneWidget,
    );
  });

  testWidgets('with no flagged pickups there is no warning', (tester) async {
    await pumpRegister(tester, children: [child('k1', 'Amo', DayStatus.isIn)]);

    expect(find.text('A pickup needs attention'), findsNothing);
  });

  testWidgets('syncs when opened', (tester) async {
    await pumpRegister(tester);

    expect(sync.synced, ['c1']);
  });

  testWidgets('a recent sync shows "Synced"', (tester) async {
    await pumpRegister(tester, lastSyncedAt: DateTime.utc(2026, 12, 14, 12, 2));

    expect(find.text('Synced 14:02'), findsOneWidget);
  });

  testWidgets('an old sync shows the offline text', (tester) async {
    await pumpRegister(tester, lastSyncedAt: DateTime.utc(2026, 12, 14, 8, 2));

    expect(find.text('Offline · last synced 10:02'), findsOneWidget);
  });

  testWidgets('says so when there are no children', (tester) async {
    await pumpRegister(tester);

    expect(
      find.text('No children synced yet. Pull down to sync.'),
      findsOneWidget,
    );
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await pumpRegister(
      tester,
      children: three,
      size: const Size(320, 568),
      textScale: 2,
    );

    await tester.scrollUntilVisible(find.text('Cara Test'), 200);
    expect(tester.takeException(), isNull);
  });
}
