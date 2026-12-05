import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/utils/fuzzy_search.dart';

class ParsedFormulaLine {
  final String rawName;
  final double amount;
  final double dilutionPercent;
  final Material? matchedMaterial;

  const ParsedFormulaLine({
    required this.rawName,
    required this.amount,
    required this.dilutionPercent,
    required this.matchedMaterial,
  });
}

/// Parses pasted formula lines (e.g. "Bergamot 120", "Ambroxan 10%: 45.5 g")
/// and matches each against [catalog] using [fuzzyFilter].
class FormulaTextParser {
  FormulaTextParser._();

  static final RegExp _lineRegex = RegExp(
    r'^\s*(?:[-*•]|\d+[.)])?\s*(.+?)\s*[:\-–\t, ]+\s*(\d+(?:\.\d+)?)\s*(?:g|gr|grams|ppt|%)?\s*$',
    caseSensitive: false,
  );
  static final RegExp _dilutionRegex = RegExp(r'(\d+(?:\.\d+)?)\s*%');

  static List<ParsedFormulaLine> parseLines(
    String input,
    List<Material> catalog,
  ) {
    final results = <ParsedFormulaLine>[];
    for (final rawLine in input.split('\n')) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;
      final match = _lineRegex.firstMatch(line);
      if (match == null) continue;

      var namePart = match.group(1)!.trim();
      final amount = double.tryParse(match.group(2) ?? '');
      if (amount == null || amount <= 0) continue;

      double dilution = 100.0;
      final dilMatch = _dilutionRegex.firstMatch(namePart);
      if (dilMatch != null) {
        final d = double.tryParse(dilMatch.group(1)!);
        if (d != null && d > 0 && d <= 100) {
          dilution = d;
        }
        namePart = namePart.replaceFirst(_dilutionRegex, '').trim();
      }

      Material? best;
      if (namePart.isNotEmpty && catalog.isNotEmpty) {
        final matches = fuzzyFilter<Material>(
          items: catalog,
          query: namePart,
          getters: [
            (m) => m.name,
            (m) => m.casNumber ?? '',
          ],
        );
        if (matches.isNotEmpty) {
          best = matches.first;
        }
      }

      results.add(
        ParsedFormulaLine(
          rawName: namePart,
          amount: amount,
          dilutionPercent: dilution,
          matchedMaterial: best,
        ),
      );
    }
    return results;
  }
}
