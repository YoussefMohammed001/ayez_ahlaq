import 'package:ayez_ahlaq/core/helpers/phone_dial_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('local, plus and double zero formats all become the same number', () {
    expect(PhoneDialFormat.international('01008451421'), '201008451421');
    expect(PhoneDialFormat.international('+201008451421'), '201008451421');
    expect(PhoneDialFormat.international('00201008451421'), '201008451421');
    expect(PhoneDialFormat.international('201008451421'), '201008451421');
    expect(PhoneDialFormat.international('1008451421'), '201008451421');
  });

  test('spaces and dashes are ignored', () {
    expect(PhoneDialFormat.international('010 0845-1421'), '201008451421');
  });

  test('empty or missing numbers give nothing', () {
    expect(PhoneDialFormat.international(null), isNull);
    expect(PhoneDialFormat.international('  '), isNull);
    expect(PhoneDialFormat.dialUri(''), isNull);
  });

  test('the dial link uses the international number', () {
    expect(
      PhoneDialFormat.dialUri('01008451421').toString(),
      'tel:+201008451421',
    );
  });
}
