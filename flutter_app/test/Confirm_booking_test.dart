import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_project/screens/admin_booking_form.dart';

void main() {
  Widget buildTestWidget() {
    return const MaterialApp(
      home: AdminBookingForm(),
    );
  }

  testWidgets('1. All fields empty shows validation errors and no success message',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());

    await tester.tap(find.text('Creat Reservation'));
    await tester.pump();

    expect(find.text('Please enter passenger name'), findsOneWidget);
    expect(find.text('Please enter phone number'), findsOneWidget);
    expect(find.text('Please enter national ID'), findsOneWidget);
    expect(find.text('Please enter email'), findsOneWidget);
    expect(find.text('Reservation created successfully'), findsNothing);
  });

  testWidgets('2. Partial input (name only) shows remaining field errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());

    await tester.enterText(find.byType(TextFormField).at(0), 'Sara Ahmed');
    await tester.tap(find.text('Creat Reservation'));
    await tester.pump();

    expect(find.text('Please enter passenger name'), findsNothing);
    expect(find.text('Please enter phone number'), findsOneWidget);
    expect(find.text('Please enter national ID'), findsOneWidget);
    expect(find.text('Please enter email'), findsOneWidget);
    expect(find.text('Reservation created successfully'), findsNothing);
  });

  testWidgets('3. All fields filled shows success SnackBar',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());

    await tester.enterText(find.byType(TextFormField).at(0), 'Sara Ahmed');
    await tester.enterText(find.byType(TextFormField).at(1), '0501234567');
    await tester.enterText(find.byType(TextFormField).at(2), '1098765432');
    await tester.enterText(find.byType(TextFormField).at(3), 'sara@example.com');

    await tester.tap(find.text('Creat Reservation'));
    await tester.pump();

    expect(find.text('Reservation created successfully'), findsOneWidget);
  });

  testWidgets('4. Fields are cleared after successful booking confirmation',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sara Ahmed');
    await tester.enterText(fields.at(1), '0501234567');
    await tester.enterText(fields.at(2), '1098765432');
    await tester.enterText(fields.at(3), 'sara@example.com');

    await tester.tap(find.text('Creat Reservation'));
    await tester.pump();

    expect(tester.widget<TextFormField>(fields.at(0)).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(fields.at(1)).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(fields.at(2)).controller!.text, isEmpty);
    expect(tester.widget<TextFormField>(fields.at(3)).controller!.text, isEmpty);
  });

  testWidgets('5. Retry after failed validation succeeds when completed',
      (WidgetTester tester) async {
    await tester.pumpWidget(buildTestWidget());

    await tester.tap(find.text('Creat Reservation'));
    await tester.pump();
    expect(find.text('Reservation created successfully'), findsNothing);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Sara Ahmed');
    await tester.enterText(fields.at(1), '0501234567');
    await tester.enterText(fields.at(2), '1098765432');
    await tester.enterText(fields.at(3), 'sara@example.com');

    await tester.tap(find.text('Creat Reservation'));
    await tester.pump();

    expect(find.text('Reservation created successfully'), findsOneWidget);
  });
}
