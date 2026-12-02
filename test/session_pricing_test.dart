import 'package:flutter_test/flutter_test.dart';
import 'package:playhub_manager/domain/session_pricing.dart';

void main() {
  group('Session pricing', () {
    test('minute billing uses actual elapsed time and rounds to full minute', () {
      expect(SessionPricing.billableMinutes(const Duration(seconds: 61), RoundingPolicy.minute), 1);
      expect(SessionPricing.billableMinutes(const Duration(seconds: 119), RoundingPolicy.minute), 2);
    });
    test('nearest five minute policy', () {
      expect(SessionPricing.billableMinutes(const Duration(minutes: 7), RoundingPolicy.nearestFive), 5);
      expect(SessionPricing.billableMinutes(const Duration(minutes: 8), RoundingPolicy.nearestFive), 10);
    });
    test('price uses the session snapshot', () {
      expect(SessionPricing.gameAmount(elapsed: const Duration(minutes: 30), hourlySnapshot: 60), 30);
    });
    test('invoice adds products and additions then subtracts discount', () {
      expect(SessionPricing.invoiceTotal(game: 40, products: 20, additions: 5, discount: 10), 55);
      expect(SessionPricing.invoiceTotal(game: 1, products: 0, discount: 9), 0);
    });
  });
}
