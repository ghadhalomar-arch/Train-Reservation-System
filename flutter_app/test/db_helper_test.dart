import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_project/database/db_helper.dart';

void main() {
final dbHelper = DBHelper.instance;

group('Functional Tests - Capacity Validation', () {
test('Accepts positive capacity', () {
expect(dbHelper.validateCapacity(100), true);
});

test('Rejects zero capacity', () {
  expect(dbHelper.validateCapacity(0), false);
});

test('Rejects negative capacity', () {
  expect(dbHelper.validateCapacity(-5), false);
});
});

group('Functional Tests - Price Validation', () {
test('Accepts positive price', () {
expect(dbHelper.validatePrice(200.0), true);
});

test('Rejects zero price', () {
  expect(dbHelper.validatePrice(0.0), false);
});

test('Rejects negative price', () {
  expect(dbHelper.validatePrice(-10.0), false);
});
});

group('Non-Functional Tests', () {
test('Performance Test - Validation operations execute quickly', () {
const iterations = 10000;
final stopwatch = Stopwatch()..start();

  for (var i = 0; i < iterations; i++) {
    dbHelper.validateCapacity(100);
    dbHelper.validatePrice(200.0);
  }

  stopwatch.stop();

  expect(stopwatch.elapsedMilliseconds, lessThan(2000));
});

test('Reliability Test - Validation results remain stable', () {
  for (var i = 0; i < 1000; i++) {
    expect(dbHelper.validateCapacity(100), true);
    expect(dbHelper.validateCapacity(0), false);
    expect(dbHelper.validatePrice(200.0), true);
    expect(dbHelper.validatePrice(0.0), false);
  }
});

test('Output Consistency Test - Same inputs produce same outputs', () {
  final capacityResults = List.generate(
    100,
    (_) => dbHelper.validateCapacity(100),
  );

  final priceResults = List.generate(
    100,
    (_) => dbHelper.validatePrice(200.0),
  );

  expect(capacityResults.every((result) => result == true), true);
  expect(priceResults.every((result) => result == true), true);
});
});
}
