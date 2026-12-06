import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';

enum StabilityWarningKind {
  schiffBase,
  highVanillin,
  aldehydeOxidation,
  lowStrengthCloudiness,
}

class StabilityWarning {
  final String title;
  final String detail;
  final bool isHighRisk;
  final StabilityWarningKind? kind;

  const StabilityWarning({
    required this.title,
    required this.detail,
    this.isHighRisk = false,
    this.kind,
  });
}

/// Evaluates chemical discoloration, Schiff base, oxidation, and cloudiness risks.
class StabilityAdvisorService {
  StabilityAdvisorService._();

  static List<StabilityWarning> evaluate(
    List<FormulaItemWithMaterial> items, {
    required double targetConcentrationPercent,
  }) {
    if (items.isEmpty) return const [];
    final totalPpt =
        items.fold<double>(0.0, (s, i) => s + i.item.partsPerThousand);
    if (totalPpt <= 0) return const [];

    bool hasVanillin = false;
    bool hasAmineOrIndole = false;
    bool hasAntioxidant = false;
    double vanillinPpt = 0.0;
    double aldehydePpt = 0.0;
    double citrusPpt = 0.0;

    for (final row in items) {
      final name = row.material.name.toLowerCase();
      final neatPpt =
          row.item.partsPerThousand * (row.item.specifiedDilutionPercent / 100);

      if (name.contains('vanillin') || name.contains('heliotrop')) {
        hasVanillin = true;
        vanillinPpt += neatPpt;
      }
      if (name.contains('methyl anthranilate') ||
          name.contains('indole') ||
          name.contains('aurantiol')) {
        hasAmineOrIndole = true;
      }
      if (name.contains('bht') || name.contains('tocopherol') || name.contains('vitamin e')) {
        hasAntioxidant = true;
      }
      if (name.contains('aldehyde') ||
          name.contains('citral') ||
          name.contains('lilial') ||
          name.contains('triplal')) {
        aldehydePpt += neatPpt;
      }
      if (name.contains('bergamot') ||
          name.contains('lemon') ||
          name.contains('orange') ||
          name.contains('grapefruit') ||
          name.contains('mandarin') ||
          name.contains('limonene')) {
        citrusPpt += neatPpt;
      }
    }

    final warnings = <StabilityWarning>[];

    if (hasVanillin && hasAmineOrIndole) {
      warnings.add(
        const StabilityWarning(
          title: 'Schiff Base & Browning Risk',
          detail:
              'Vanillin/aldehydes combined with Methyl Anthranilate or Indole can darken significantly over maceration.',
          isHighRisk: true,
          kind: StabilityWarningKind.schiffBase,
        ),
      );
    }

    if ((vanillinPpt / totalPpt) > 0.08) {
      warnings.add(
        const StabilityWarning(
          title: 'High Vanillin Color Shift',
          detail:
              'Over 8% neat vanillin/ethyl vanillin can turn amber/brown in UV light; store in amber glass.',
          kind: StabilityWarningKind.highVanillin,
        ),
      );
    }

    if ((aldehydePpt / totalPpt) > 0.05 && !hasAntioxidant) {
      warnings.add(
        const StabilityWarning(
          title: 'Aldehyde Oxidation Advisory',
          detail:
              'Significant aldehyde/citral load without BHT or Tocopherol; keep chilled and nitrogen-blanketed if possible.',
          kind: StabilityWarningKind.aldehydeOxidation,
        ),
      );
    }

    if ((citrusPpt / totalPpt) > 0.25 && targetConcentrationPercent < 12.0) {
      warnings.add(
        const StabilityWarning(
          title: 'Potential Cloudiness at Low Strength',
          detail:
              'High terpene/citrus ratio (>25%) in <12% concentration may haze if water is added; chill-filter before bottling.',
          kind: StabilityWarningKind.lowStrengthCloudiness,
        ),
      );
    }

    return warnings;
  }
}
