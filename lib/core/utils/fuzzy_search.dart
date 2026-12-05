import 'package:fuzzy/fuzzy.dart';

/// Filters [items] by [query], prioritizing exact substring matches first and
/// falling back to typo-tolerant fuzzy matches for queries of 3+ characters.
List<T> fuzzyFilter<T>({
  required List<T> items,
  required String query,
  required List<String Function(T)> getters,
  double threshold = 0.35,
}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty || items.isEmpty) return items;

  final exact = <T>[];
  final seen = <T>{};

  for (final item in items) {
    for (final get in getters) {
      if (get(item).toLowerCase().contains(q)) {
        if (seen.add(item)) exact.add(item);
        break;
      }
    }
  }

  if (q.length < 3) return exact;

  final fuzzy = Fuzzy<T>(
    items,
    options: FuzzyOptions<T>(
      threshold: threshold,
      minMatchCharLength: 2,
      keys: [
        for (int i = 0; i < getters.length; i++)
          WeightedKey<T>(
            name: 'k$i',
            getter: getters[i],
            weight: i == 0 ? 2.0 : 1.0,
          ),
      ],
    ),
  );

  for (final res in fuzzy.search(q)) {
    if (seen.add(res.item)) {
      exact.add(res.item);
    }
  }
  return exact;
}
