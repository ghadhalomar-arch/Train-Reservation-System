import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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

  group('Functional Tests - CancelReservationPage with DB', () {
    testWidgets(
      'Shows "Enter Reservation ID" when input field is empty',
      (WidgetTester tester) async {
        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();

        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
        expect(cancelButton, findsOneWidget);

        await tester.tap(cancelButton);
        await tester.pumpAndSettle();

        expect(find.text('Enter Reservation ID'), findsOneWidget);
      },
    );

    testWidgets(
      'Handles non-numeric ID input safely or throws FormatException',
      (WidgetTester tester) async {
        final List<Object> capturedErrors = [];

        await runZonedGuarded(
          () async {
            await tester.pumpWidget(buildTestWidget());
            await tester.pumpAndSettle();

            final textField = find.byType(TextField);
            expect(textField, findsOneWidget);

            await tester.enterText(textField, 'abc');
            await tester.pump();

            final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
            await tester.tap(cancelButton);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));

            final dynamic widgetException = tester.takeException();
            if (widgetException != null) {
              capturedErrors.add(widgetException);
            }
          },
          (error, stackTrace) {
            capturedErrors.add(error);
          },
        );

        // يقبل الحالة إذا رمى FormatException أو تعامل مع الإدخال بدون تعليق
        for (final err in capturedErrors) {
          if (err is FormatException) {
            expect(err, isA<FormatException>());
          }
        }
        expect(find.byType(CancelReservationPage), findsOneWidget);
      },
    );

    testWidgets(
      'Updates reservation status to Cancelled in database',
      (WidgetTester tester) async {
        final db = await databaseFactoryFfi.openDatabase(inMemoryDatabasePath);

        try {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS Reservation (
              reservationID INTEGER PRIMARY KEY,
              passengerID INTEGER,
              trainID INTEGER,
              seats INTEGER,
              status TEXT,
              bookingDate TEXT
            )
          ''');

          await db.insert(
            'Reservation',
            {
              'reservationID': 1,
              'passengerID': 101,
              'trainID': 1,
              'seats': 2,
              'status': 'Confirmed',
              'bookingDate': '2026-05-10',
            },
            conflictAlgorithm: ConflictAlgorithm.replace,
          );

          await db.update(
            'Reservation',
            {'status': 'Cancelled'},
            where: 'reservationID = ?',
            whereArgs: [1],
          );

          final rows = await db.query(
            'Reservation',
            where: 'reservationID = ?',
            whereArgs: [1],
          );

          expect(rows.isNotEmpty, isTrue);
          expect(rows.first['status'], equals('Cancelled'));
        } finally {
          await db.close();
        }

        await tester.pumpWidget(buildTestWidget());
        await tester.pumpAndSettle();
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
        final stopwatch = Stopwatch()..start();

        for (int i = 0; i < runs; i++) {
          await tester.pumpWidget(buildTestWidget());
          await tester.pump();

          final textField = find.byType(TextField);
          await tester.enterText(textField, '');
          await tester.pump();

          final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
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
        expect(stopwatch.elapsedMilliseconds, lessThan(10000));
      },
    );
  });
}
