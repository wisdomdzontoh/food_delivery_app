/*
 * formatters_test.dart - unit tests for display formatting.
 **/
import 'package:flutter_test/flutter_test.dart';

import 'package:food_delivery_app/core/utils/formatters.dart';

/*
 * main - money, counts, dates and card masking.
 **/
void main() {
  test('money drops .00 and pads cents', () {
    expect(Formatters.money(4000), r'$40');
    expect(Formatters.money(1020), r'$10.20');
    expect(Formatters.money(1005), r'$10.05');
    expect(Formatters.money(0), r'$0');
  });

  test('itemCount pads and pluralises', () {
    expect(Formatters.itemCount(1), '01 Item');
    expect(Formatters.itemCount(3), '03 Items');
  });

  test('shortDateTime and clockTime', () {
    final time = DateTime(2026, 1, 29, 20, 5);
    expect(Formatters.shortDateTime(time), '29 Jan, 20:05');
    expect(Formatters.clockTime(time), '8:05 pm');
    expect(Formatters.clockTime(DateTime(2026, 1, 1, 0, 30)), '12:30 am');
  });

  test('maskedCard keeps only the last four digits', () {
    expect(Formatters.maskedCard('4436'), '*************4436');
  });
}
