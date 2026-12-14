import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/account/providers/active_view_controller.dart';
import 'package:kito/Features/account/providers/me_provider.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/api/generated/me/models/my_membership.dart';

import '../../helpers/fake_auth.dart';
import '../../helpers/fake_data.dart';
import '../../helpers/fake_view.dart';

void main() {
  late FakeViewStore store;

  Future<ProviderContainer> start(
    List<MyMembership> memberships, {
    String? saved,
  }) async {
    store = FakeViewStore(saved);
    final container = ProviderContainer.test(
      overrides: [
        authServiceProvider.overrideWithValue(FakeAuthServices(signedIn: true)),
        activeViewStoreProvider.overrideWithValue(store),
        meProvider.overrideWith((ref) async => me(memberships)),
      ],
    );
    await container.read(meProvider.future);
    await container.read(activeViewControllerProvider.future);
    return container;
  }

  ActiveView? viewOf(ProviderContainer c) =>
      c.read(activeViewControllerProvider).value;

  test('the default is the teacher membership when there is one', () async {
    final c = await start([parentAt, teacherAt]);

    expect(viewOf(c), (centreId: 'c1', role: ViewRole.practitioner));
    expect(store.value, 'practitioner|c1'); // remembered
  });

  test('without a teacher membership the default is parent', () async {
    final c = await start([parentAt]);

    expect(viewOf(c), (centreId: 'c2', role: ViewRole.parent));
  });

  test('a remembered choice wins over the default', () async {
    final c = await start([teacherAt, parentAt], saved: 'parent|c2');

    expect(viewOf(c)?.role, ViewRole.parent);
  });

  test('switchTo changes the view and remembers it', () async {
    final c = await start([teacherAt, parentAt]);

    await c.read(activeViewControllerProvider.notifier).switchTo(parentAt);

    expect(viewOf(c), (centreId: 'c2', role: ViewRole.parent));
    expect(store.value, 'parent|c2');
  });

  test('logging out clears it', () async {
    final c = await start([teacherAt]);

    await c.read(activeViewControllerProvider.notifier).clear();

    expect(viewOf(c), isNull);
    expect(store.value, isNull);
  });
}
