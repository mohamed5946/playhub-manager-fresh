import 'dart:math' as math;

enum SessionType { payAsYouPlay, fixed, vip }
enum RoundingPolicy { minute, nearestFive, nearestFifteen }

class SessionPricing {
  static int billableMinutes(Duration elapsed, RoundingPolicy policy) {
    final actual = math.max(0, elapsed.inSeconds);
    final minutes = actual / 60;
    final step = switch (policy) { RoundingPolicy.minute => 1, RoundingPolicy.nearestFive => 5, RoundingPolicy.nearestFifteen => 15 };
    return (minutes / step).round() * step;
  }

  static double gameAmount({required Duration elapsed, required double hourlySnapshot,
    RoundingPolicy policy = RoundingPolicy.minute, double minimumAmount = 0}) {
    final amount = billableMinutes(elapsed, policy) / 60 * hourlySnapshot;
    return math.max(minimumAmount, amount);
  }

  static double invoiceTotal({required double game, required double products,
    double additions = 0, double discount = 0}) => math.max(0, game + products + additions - discount);
}
