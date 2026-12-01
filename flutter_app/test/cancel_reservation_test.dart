import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/screens/Cancel_screen.dart';

void main() {
  Widget buildTestWidget() {
    return const MaterialApp(
      home: CancelReservationPage(),
    );
  }

  group('Functional Tests - CancelReservationPage', () {
    testWidgets(
      'Shows "Enter Reservation ID" when input field is empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
        await tester.tap(cancelButton);
        await tester.pump();

        expect(find.text('Enter Reservation ID'), findsOneWidget);
      },
    );

    testWidgets(
      'Throws FormatException when non-numeric ID is entered',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final textField = find.byType(TextField);
        await tester.enterText(textField, 'abc');

        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
        await tester.tap(cancelButton);
        await tester.pump();

        final dynamic exception = tester.takeException();
        expect(exception, isA<FormatException>());
      },
    );
  });

  group('Non-Functional Tests - CancelReservationPage', () {
    testWidgets(
      'Measures execution speed, stability across repeated runs, and output consistency',
      (WidgetTester tester) async {
        const int runs = 5;
        final List<bool> runResults = [];
        final stopwatch = Stopwatch()..start();

        for (int i = 0; i < runs; i++) {
          await tester.pumpWidget(buildTestWidget());

          final textField = find.byType(TextField);
          await tester.enterText(textField, '');

          final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
          await tester.tap(cancelButton);
          await tester.pump();

          final bool messageShown =
              find.text('Enter Reservation ID').evaluate().isNotEmpty;
          runResults.add(messageShown);

          // Reset widget tree cleanly for the next iteration
          await tester.pumpWidget(const SizedBox.shrink());
        }

        stopwatch.stop();

        // 1. Stability: all repeated runs completed without unhandled exceptions
        expect(runResults.length, equals(runs));
        expect(tester.takeException(), isNull);

        // 2. Output consistency: every run produced the exact same expected result
        expect(runResults.every((result) => result == true), isTrue);

        // 3. Performance / Speed: repeated runs finish within an acceptable time budget
        expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      },
    );
  });
}
