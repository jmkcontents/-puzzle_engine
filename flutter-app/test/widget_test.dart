// Widget test for Find JM app

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:puzzle_app/main.dart';

void main() {
  testWidgets('App launches with title screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FindJMApp());

    // Verify that the title screen shows
    expect(find.text('Find JM!'), findsOneWidget);
    expect(find.text('START'), findsOneWidget);
  });
}
