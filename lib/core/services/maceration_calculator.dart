/// Calculates finished perfume batch weights strictly by mass (w/w% in grams).
class MacerationBatchWeights {
  final double oilGrams;
  final double alcoholGrams;
  final double waterGrams;
  final double totalBatchGrams;

  const MacerationBatchWeights({
    required this.oilGrams,
    required this.alcoholGrams,
    required this.waterGrams,
    required this.totalBatchGrams,
  });
}

class MacerationCalculator {
  MacerationCalculator._();

  static MacerationBatchWeights calculate({
    required double oilGrams,
    required double targetConcentrationPercent,
    required double waterPercent,
  }) {
    if (oilGrams <= 0 || targetConcentrationPercent <= 0) {
      return const MacerationBatchWeights(
        oilGrams: 0,
        alcoholGrams: 0,
        waterGrams: 0,
        totalBatchGrams: 0,
      );
    }

    final safeConc = targetConcentrationPercent.clamp(0.1, 100.0);
    final maxWater = (100.0 - safeConc).clamp(0.0, 100.0);
    final safeWater = waterPercent.clamp(0.0, maxWater);

    final totalBatch = oilGrams / (safeConc / 100.0);
    final waterGrams = totalBatch * (safeWater / 100.0);
    final alcoholGrams = (totalBatch - oilGrams - waterGrams).clamp(0.0, totalBatch);

    return MacerationBatchWeights(
      oilGrams: oilGrams,
      alcoholGrams: alcoholGrams,
      waterGrams: waterGrams,
      totalBatchGrams: totalBatch,
    );
  }
}
