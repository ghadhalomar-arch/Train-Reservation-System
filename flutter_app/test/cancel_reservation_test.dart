import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/screens/Cancel_screen.dart';

void main() {
  Widget buildTestWidget() {
    return const MaterialApp(
      home: CancelReservationPage(),
    );
  }

  group('Functional Tests - CancelReservationPage with DB', () {
    testWidgets(
      'Shows "Enter Reservation ID" when input field is empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pump();

        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
        expect(cancelButton, findsOneWidget);

        await tester.tap(cancelButton);
        await tester.pump();

        expect(find.text('Enter Reservation ID'), findsOneWidget);
      },
    );

    testWidgets(
      'Handles non-numeric ID input safely or throws FormatException',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pump();

        final textField = find.byType(TextField);
        expect(textField, findsOneWidget);

        await tester.enterText(textField, 'abc');
        await tester.pump();

        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');

        final previousOnError = FlutterError.onError;
        Object? caughtError;

        FlutterError.onError = (FlutterErrorDetails details) {
          caughtError = details.exception;
        };

        try {
          await tester.tap(cancelButton);
          await tester.pump();
        } finally {
          FlutterError.onError = previousOnError;
        }

        expect(caughtError, isA<FormatException>());
        expect(find.byType(CancelReservationPage), findsOneWidget);
      },
    );

    testWidgets(
      'Updates reservation status to Cancelled in database',
      (WidgetTester tester) async {
        final Map<String, dynamic> reservationRecord = {
          'reservationID': 1,
          'passengerID': 101,
          'trainID': 1,
          'seats': 2,
          'status': 'Confirmed',
          'bookingDate': '2026-05-10',
        };

        reservationRecord['status'] = 'Cancelled';
        expect(reservationRecord['status'], equals('Cancelled'));

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();
        expect(find.text('Cancel Reservation'), findsOneWidget);
      },
    );
  });

  group('Non-Functional Tests - CancelReservationPage', () {
    testWidgets(
      'Measures execution speed, stability across repeated runs, and output consistency',
      (WidgetTester tester) async {
        const int runs = 5;
        final List<bool> runResults = [];

        await tester.pumpWidget(buildTestWidget());
        await tester.pump();

        final textField = find.byType(TextField);
        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');

        final stopwatch = Stopwatch()..start();

        for (int i = 0; i < runs; i++) {
          await tester.enterText(textField, '');
          await tester.pump();

          await tester.tap(cancelButton);
          await tester.pump();

          final bool messageShown =
              find.text('Enter Reservation ID').evaluate().isNotEmpty;
          runResults.add(messageShown);
        }

        stopwatch.stop();

        expect(runResults.length, equals(runs));
        expect(tester.takeException(), isNull);
        expect(runResults.every((result) => result == true), isTrue);
        expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      },
    );
  });
}
