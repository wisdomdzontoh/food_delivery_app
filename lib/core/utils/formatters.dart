/*
 * formatters.dart - turns raw values into display text.
 * Money is stored as integer cents everywhere: doubles cannot hold
 * 0.10 exactly, so adding prices as doubles drifts by fractions of a cent.
 **/

/*
 * Formatters - pure functions, so they are trivial to unit test.
 **/
abstract final class Formatters {
  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /*
   * money - 4000 -> "$40", 1020 -> "$10.20" (Figma drops ".00").
   **/
  static String money(int cents) {
    final dollars = cents ~/ 100;
    final rest = cents % 100;
    if (rest == 0) return '\$$dollars';
    return '\$$dollars.${rest.toString().padLeft(2, '0')}';
  }

  /*
   * minutes - 20 -> "20 min".
   **/
  static String minutes(int value) => '$value min';

  /*
   * itemCount - 3 -> "03 Items", 1 -> "01 Item".
   **/
  static String itemCount(int count) =>
      '${count.toString().padLeft(2, '0')} ${count == 1 ? 'Item' : 'Items'}';

  /*
   * shortDateTime - "29 Jan, 12:30" (24-hour clock, as in Figma).
   **/
  static String shortDateTime(DateTime value) {
    final hh = value.hour.toString().padLeft(2, '0');
    final mm = value.minute.toString().padLeft(2, '0');
    return '${value.day.toString().padLeft(2, '0')} '
        '${_months[value.month - 1]}, $hh:$mm';
  }

  /*
   * clockTime - "8:12 pm" for chat bubbles.
   **/
  static String clockTime(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final mm = value.minute.toString().padLeft(2, '0');
    return '$hour:$mm ${value.hour < 12 ? 'am' : 'pm'}';
  }

  /*
   * maskedCard - "4321" -> "*************4321" (only last 4 kept).
   **/
  static String maskedCard(String last4) => '${'*' * 13}$last4';
}
