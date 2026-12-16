import 'package:ayez_ahlaq/core/helpers/maps_search_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('an address becomes a google maps search link', () {
    final url = MapsSearchUrl.of('شارع التحرير، الشروق');

    expect(url, startsWith('https://www.google.com/maps/search/?api=1&query='));
    expect(Uri.parse(url!).queryParameters['query'], 'شارع التحرير، الشروق');
  });

  test('a blank address gives no link', () {
    expect(MapsSearchUrl.of(null), isNull);
    expect(MapsSearchUrl.of('   '), isNull);
  });
}
