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
        await tester.pumpAndSettle();

        final dynamic exception = tester.takeException();
        expect(exception, isA<FormatException>());
      },
    );

    testWidgets(
      'Updates reservation status to Cancelled in database',
      (WidgetTester tester) async {
        // Ensure reservation 1 starts as Confirmed
        await DBHelper.instance.updateReservationStatus(1, 'Confirmed');
        final before = await DBHelper.instance.getReservation(1);
        expect(before?['status'], equals('Confirmed'));

        await tester.pumpWidget(buildTestWidget());

        final textField = find.byType(TextField);
        await tester.enterText(textField, '1');

        final cancelButton = find.widgetWithText(ElevatedButton, 'Cancel');
        await tester.tap(cancelButton);
        await tester.pumpAndSettle();

        expect(find.text('Reservation Cancelled'), findsOneWidget);

        final after = await DBHelper.instance.getReservation(1);
        expect(after?['status'], equals('Cancelled'));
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

          await tester.pumpWidget(const SizedBox.shrink());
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
