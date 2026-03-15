import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:staffly_worker_app/app.dart';

void main() {
  testWidgets('App launches successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const StafflyApp());

    // Verify that the app launches without errors
    expect(find.byType(StafflyApp), findsOneWidget);
  });
}
