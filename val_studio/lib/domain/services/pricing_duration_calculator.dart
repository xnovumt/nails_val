import '../models/addon.dart';
import '../models/nail_design.dart';

class QuoteBreakdown {
  const QuoteBreakdown({
    required this.totalDurationMin,
    required this.totalPriceUsd,
    required this.depositUsd,
  });

  final int totalDurationMin;
  final double totalPriceUsd;
  final double depositUsd;

  String get formattedDuration {
    final hours = totalDurationMin ~/ 60;
    final mins = totalDurationMin % 60;
    if (hours == 0) return '${mins}min';
    if (mins == 0) return '${hours}h';
    return '${hours}h ${mins}min';
  }

  String get formattedPrice => '\$${totalPriceUsd.toStringAsFixed(0)} USD';
  String get formattedDeposit => '\$${depositUsd.toStringAsFixed(0)}';
}

class PricingDurationCalculator {
  static const int removalDurationMin = 20;
  static const double removalPriceUsd = 10.0;
  static const double minDepositUsd = 15.0;

  static QuoteBreakdown calculate({
    required NailDesign design,
    required NailLength length,
    required bool hasRemoval,
    required List<DesignAddon> selectedAddons,
  }) {
    var totalMin = design.baseDurationMin + length.extraDurationMin;
    var totalPrice = design.basePriceUsd + length.extraPriceUsd;

    if (hasRemoval) {
      totalMin += removalDurationMin;
      totalPrice += removalPriceUsd;
    }

    for (final addon in selectedAddons) {
      totalMin += addon.extraDurationMin;
      totalPrice += addon.extraPriceUsd;
    }

    final rawDeposit = (totalPrice * 0.25).roundToDouble();
    final deposit = rawDeposit < minDepositUsd ? minDepositUsd : rawDeposit;

    return QuoteBreakdown(
      totalDurationMin: totalMin,
      totalPriceUsd: totalPrice,
      depositUsd: deposit,
    );
  }
}
