import 'package:flutter_test/flutter_test.dart';
import 'package:my_flutter_project/database/db_helper.dart';

void main() {
final dbHelper = DBHelper.instance;

group('validateCapacity Tests', () {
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

group('validatePrice Tests', () {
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
}
