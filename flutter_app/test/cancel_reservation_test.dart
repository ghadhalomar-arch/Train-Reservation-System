
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../lib/database/db_helper.dart';
import '../lib/screens/Cancel_screen.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Widget buildTestWidget({DBHelper? dbHelper}) {
    return MaterialApp(
      home: CancelReservationPage(dbHelper: dbHelper),
    );
  }

  group('Functional Tests - CancelReservationPage', () {
    testWidgets(
      'Shows Enter Reservation ID when input is empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final cancelButton = find.widgetWithText(
          ElevatedButton,
          'Cancel',
        );

        expect(cancelButton, findsOneWidget);

        await tester.tap(cancelButton);
        await tester.pump();

        expect(find.text('Enter Reservation ID'), findsOneWidget);
      },
    );

    testWidgets(
      'Handles non-numeric ID input safely',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final textField = find.byType(TextField);

        await tester.enterText(textField, 'abc');
        await tester.tap(
          find.widgetWithText(ElevatedButton, 'Cancel'),
        );
        await tester.pump();

        expect(find.text('Invalid Reservation ID'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Updates reservation status to Cancelled in SQLite database',
      (WidgetTester tester) async {
        final tempDirectory =
            await Directory.systemTemp.createTemp(
          'train_reservation_test_',
        );

        final testDbHelper = DBHelper.forTesting(
          join(tempDirectory.path, 'test_database.db'),
        );

        try {
          // Create and initialize the real SQLite test database.
          await testDbHelper.database;

          // Confirm that reservation 1 exists before cancellation.
          final reservationBefore =
              await testDbHelper.getReservation(1);

          expect(reservationBefore, isNotNull);
          expect(reservationBefore!['status'], 'Confirmed');

          // Open the actual cancellation page using this test database.
          await tester.pumpWidget(
            buildTestWidget(dbHelper: testDbHelper),
          );

          await tester.enterText(
            find.byType(TextField),
            '1',
          );

          await tester.tap(
            find.widgetWithText(ElevatedButton, 'Cancel'),
          );

          await tester.pumpAndSettle();

          // Read the reservation again from SQLite.
          final reservationAfter =
              await testDbHelper.getReservation(1);

          expect(reservationAfter, isNotNull);
          expect(reservationAfter!['status'], 'Cancelled');

          expect(
            find.text('Reservation Cancelled'),
            findsOneWidget,
          );
        } finally {
          await (await testDbHelper.database).close();
          await tempDirectory.delete(recursive: true);
        }
      },
    );
  });

  group('Non-Functional Tests - CancelReservationPage', () {
    testWidgets(
      'Measures speed, stability, and output consistency',
      (WidgetTester tester) async {
        const int runs = 5;
        final List<bool> runResults = [];

        await tester.pumpWidget(buildTestWidget());

        final textField = find.byType(TextField);
        final cancelButton = find.widgetWithText(
          ElevatedButton,
          'Cancel',
        );

        final stopwatch = Stopwatch()..start();

        for (int i = 0; i < runs; i++) {
          await tester.enterText(textField, '');
          await tester.tap(cancelButton);
          await tester.pump();

          final messageShown =
              find.text('Enter Reservation ID').evaluate().isNotEmpty;

          runResults.add(messageShown);
        }

        stopwatch.stop();

        expect(runResults.length, runs);
        expect(runResults.every((result) => result), isTrue);
        expect(tester.takeException(), isNull);

        print(
          'Five repeated cancellation validation runs completed in '
          '${stopwatch.elapsedMilliseconds} ms',
        );

        expect(stopwatch.elapsedMilliseconds, lessThan(5000));
      },
    );
  });
}
