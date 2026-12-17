import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/PickupCode/presentation/views/new_pick_up_code.dart';
import 'package:kito/Features/PickupCode/providers/my_pickup_codes_provider.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/core/api/api_client.dart';
import 'package:kito/core/helpers/sa_time.dart';

import '../../helpers/fake_data.dart';
import '../../helpers/screen.dart';

void main() {
  testWidgets('loads the codes again after creating one', (tester) async {
    var loads = 0;
    // Answers with a new code, without a server
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 201,
              data: <String, Object?>{
                'id': 'p1',
                'qrToken': 'token',
                'backupCode': 'KT-4F7Q9X',
                'collectorName': 'Thandi Nkosi',
                'validFrom': '2026-12-14T13:00:00Z',
                'validUntil': '2026-12-14T16:00:00Z',
              },
            ),
          ),
        ),
      );
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          dioProvider.overrideWithValue(dio),
          clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 14, 8)),
          meProvider.overrideWith((ref) async => me([parentAt])),
          myPickupCodesProvider.overrideWith((ref) async {
            loads++;
            return [];
          }),
        ],
        // Stands in for Home, which is watching the list underneath
        child: Consumer(
          builder: (context, ref, child) {
            ref.watch(myPickupCodesProvider);
            return child!;
          },
          child: const NewPickupCode(childId: 'k1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(loads, 1);

    await tester.tap(find.text('Create code'));
    await tester.pumpAndSettle();

    expect(loads, 2);
  });

  testWidgets('refuses a window that has already ended', (tester) async {
    // 22:00 in South Africa, after the default window of 15:00 to 18:00
    final now = DateTime.utc(2026, 12, 14, 20);
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          clockProvider.overrideWithValue(() => now),
          meProvider.overrideWith((ref) async => me([parentAt])),
        ],
        child: const NewPickupCode(childId: 'k1'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create code'));
    await tester.pump();

    expect(find.textContaining('already passed'), findsOneWidget);
  });
}
