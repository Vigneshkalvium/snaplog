// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:snaplog/app.dart';
import 'package:snaplog/data/models/worklog.dart';

void main() {
  setUpAll(() async {
    // Initialize Hive for testing (in-memory)
    Hive.init('test_hive');
    Hive.registerAdapter(WorkLogAdapter());
  });

  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Open box for testing
    await Hive.openBox<WorkLog>('worklogs');

    // Build our app and trigger a frame.
    await tester.pumpWidget(const SnapLogApp());

    // Verify app loads
    expect(find.byType(MaterialApp), findsOneWidget);

    // Close box after test
    await Hive.box<WorkLog>('worklogs').close();
  });
}
