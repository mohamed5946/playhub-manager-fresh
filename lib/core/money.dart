import 'package:intl/intl.dart';

class Money {
  static final _format = NumberFormat.currency(locale: 'ar-u-nu-latn', symbol: 'ج.م', decimalDigits: 2);
  static String format(num value) => _format.format(value);
}
