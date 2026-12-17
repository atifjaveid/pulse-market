import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pulsemarket/services/background_services.dart';

String range(String symbol, double min, double max, {bool active = true}) =>
    json.encode({
      'symbol': symbol,
      'name': symbol,
      'minPrice': min,
      'maxPrice': max,
      'isActive': active,
      'emoji': '',
    });

bool isActive(String s) => (json.decode(s) as Map)['isActive'] as bool;

void main() {
  test('only the range that fired is turned off, not every range on the coin', () {
    final ui = [range('BTC', 60000, 70000), range('BTC', 90000, 100000)];
    final fired = [PriceAlert(symbol: 'BTC', targetPrice: 70000, isAbove: true)];

    final out = deactivateFiredRanges(ui, fired);

    expect(isActive(out[0]), isFalse);
    expect(isActive(out[1]), isTrue);
  });

  test("the fired range's other bound is disarmed too", () {
    final fired = [PriceAlert(symbol: 'BTC', targetPrice: 70000, isAbove: true)];

    deactivateFiredRanges([range('BTC', 60000, 70000)], fired);

    expect(fired, contains(PriceAlert(symbol: 'BTC', targetPrice: 60000, isAbove: false)));
    expect(fired, hasLength(2));
  });

  test('other coins and inactive ranges are left as they are', () {
    final ui = [range('ETH', 3000, 4000), range('BTC', 60000, 70000, active: false)];
    final fired = [PriceAlert(symbol: 'BTC', targetPrice: 70000, isAbove: true)];

    final out = deactivateFiredRanges(ui, fired);

    expect(out, ui);
    expect(fired, hasLength(1));
  });

  test('a bound below the range turns it off', () {
    final out = deactivateFiredRanges(
      [range('SOL', 80, 120)],
      [PriceAlert(symbol: 'SOL', targetPrice: 80, isAbove: false)],
    );
    expect(isActive(out.single), isFalse);
  });
}
