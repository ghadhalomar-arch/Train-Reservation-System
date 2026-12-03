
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

  Widget buildTestWidget() {
    return const MaterialApp(
      home: CancelReservationPage(),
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

    test(
      'Updates reservation status to Cancelled in SQLite database',
      () async {
        final tempDirectory =
            await Directory.systemTemp.createTemp(
          'train_reservation_test_',
        );

        final testDbHelper = DBHelper.forTesting(
          join(tempDirectory.path, 'test_database.db'),
        );

        try {
          await testDbHelper.database;

          final before = await testDbHelper.getReservation(1);

          expect(before, isNotNull);
          expect(before!['status'], 'Confirmed');

          final updatedRows =
              await testDbHelper.updateReservationStatus(
            1,
            'Cancelled',
          );

          expect(updatedRows, 1);

          final after = await testDbHelper.getReservation(1);

          expect(after, isNotNull);
          expect(after!['status'], 'Cancelled');
        } finally {
          await (await testDbHelper.database).close();
          await tempDirectory.delete(recursive: true);
        }
      },
    );
  });

  group('Non-Functional Tests - CancelReservationPage', () {
    testWidgets(
      'Usability Test - Displays the reservation input and Cancel button',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        expect(find.byType(TextField), findsOneWidget);

        expect(
          find.widgetWithText(ElevatedButton, 'Cancel'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'Reliability Test - Handles repeated empty submissions without crashing',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final textField = find.byType(TextField);
        final cancelButton = find.widgetWithText(
          ElevatedButton,
          'Cancel',
        );

        for (int i = 0; i < 5; i++) {
          await tester.enterText(textField, '');

          await tester.tap(cancelButton);
          await tester.pump();

          expect(
            find.text('Enter Reservation ID'),
            findsOneWidget,
          );

          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Consistency Test - Shows the same message for repeated invalid inputs',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final textField = find.byType(TextField);
        final cancelButton = find.widgetWithText(
          ElevatedButton,
          'Cancel',
        );

        for (int i = 0; i < 3; i++) {
          await tester.enterText(textField, 'abc');

          await tester.tap(cancelButton);
          await tester.pump();

          expect(
            find.text('Invalid Reservation ID'),
            findsOneWidget,
          );
        }

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Performance Test - Completes empty-input validation within 5 seconds',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());

        final cancelButton = find.widgetWithText(
          ElevatedButton,
          'Cancel',
        );

        final stopwatch = Stopwatch()..start();

        await tester.tap(cancelButton);
        await tester.pump();

        stopwatch.stop();

        expect(
          find.text('Enter Reservation ID'),
          findsOneWidget,
        );

        print(
          'Empty-input validation completed in '
          '${stopwatch.elapsedMilliseconds} ms',
        );

        expect(stopwatch.elapsedMilliseconds, lessThan(5000));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
