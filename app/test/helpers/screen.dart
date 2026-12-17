import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kito/Features/auth/providers/auth_providers.dart';
import 'package:kito/i18n/strings.g.dart';

import 'fake_auth.dart';

/// Gives the test a phone-sized screen instead of the default 800x600.
void usePhone(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps one screen inside a MaterialApp, at phone size. As in the real app,
/// Riverpod is around everything, so pushed screens can use it too.
Future<void> pumpScreen(WidgetTester tester, Widget screen) {
  usePhone(tester);
  return tester.pumpWidget(
    screen is ProviderScope
        ? ProviderScope(
            overrides: screen.overrides,
            child: TranslationProvider(child: MaterialApp(home: screen.child)),
          )
        : ProviderScope(
            // Nobody is signed in, and there is no Firebase
            overrides: [
              authServiceProvider.overrideWithValue(FakeAuthServices()),
            ],
            child: TranslationProvider(child: MaterialApp(home: screen)),
          ),
  );
}
