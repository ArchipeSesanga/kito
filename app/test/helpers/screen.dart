import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gives the test a phone-sized screen instead of the default 800x600.
void usePhone(WidgetTester tester, {Size size = const Size(390, 844)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Pumps one screen inside a MaterialApp, at phone size.
Future<void> pumpScreen(WidgetTester tester, Widget screen) {
  usePhone(tester);
  return tester.pumpWidget(MaterialApp(home: screen));
}
