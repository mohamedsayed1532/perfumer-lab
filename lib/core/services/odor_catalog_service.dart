import 'dart:convert';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:perfumery_lab/core/database/app_database.dart';

enum OdorTaxonomySource {
  givudan(
    'givudan',
    'Givaudan',
    'assets/data/odor_categories_givudan.json',
    'assets/data/odor_categories_givaudan_ar.json',
  ),
  perfumersWorld(
    'perfumersworld',
    'Perfumers World',
    'assets/data/odor_categories_perfumersworld.json',
    'assets/data/odor_categories_perfumersworld_ar.json',
  ),
  scentree(
    'scentree',
    'Scentree',
    'assets/data/odor_categories_scentree.json',
    'assets/data/odor_categories_scentree_ar.json',
  );

  final String code;
  final String displayName;
  final String assetPath;
  final String assetPathAr;

  const OdorTaxonomySource(
    this.code,
    this.displayName,
    this.assetPath,
    this.assetPathAr,
  );

  String assetPathForLocale(String localeCode) =>
      localeCode == 'ar' ? assetPathAr : assetPath;

  static OdorTaxonomySource fromCode(String code) {
    return OdorTaxonomySource.values.firstWhere(
      (e) => e.code == code,
      orElse: () => OdorTaxonomySource.givudan,
    );
  }
}

/// Curated palette for manually added & edited odor families and sub-profiles.
const List<String> kOdorColorPalette = [
  '#E3BF23', // Citrus Gold
  '#AB6A18', // Ambery Resin
  '#22C55E', // Green Leaf
  '#EC4899', // Floral Pink
  '#8B5CF6', // Violet / Orris
  '#3B82F6', // Marine / Aldehydic
  '#06B6D4', // Cooling / Ozonic
  '#EF4444', // Spicy Red
  '#92400E', // Woody Cedar
  '#64748B', // Musky / Mineral
  '#F97316', // Fruity Peach
  '#A855F7', // Gourmand Vanilla
];

Color parseOdorColor(String? hex, {Color fallback = const Color(0xFF38BDF8)}) {
  if (hex == null || hex.isEmpty) return fallback;
  final clean = hex.replaceFirst('#', '').trim();
  if (clean.length == 6) {
    final val = int.tryParse('FF$clean', radix: 16);
    if (val != null) return Color(val);
  } else if (clean.length == 8) {
    final val = int.tryParse(clean, radix: 16);
    if (val != null) return Color(val);
  }
  return fallback;
}

class OdorFacet {
  final String name;
  final String? nameAr;
  final String description;
  final String? colorHex;
  final bool isCustom;

  const OdorFacet({
    required this.name,
    this.nameAr,
    this.description = '',
    this.colorHex,
    this.isCustom = false,
  });

  factory OdorFacet.fromJson(Map<String, dynamic> json, {bool isCustom = false}) {
    final rawAr = (json['nameAr'] as String?)?.trim();
    return OdorFacet(
      name: (json['name'] as String? ?? '').trim(),
      nameAr: (rawAr != null && rawAr.isNotEmpty) ? rawAr : null,
      description: (json['description'] as String? ?? '').trim(),
      colorHex: (json['color'] as String?)?.trim(),
      isCustom: json['isCustom'] as bool? ?? isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        if (nameAr != null) 'nameAr': nameAr,
        'description': description,
        if (colorHex != null) 'color': colorHex,
        'isCustom': isCustom,
      };

  OdorFacet copyWith({
    String? name,
    String? nameAr,
    String? description,
    String? colorHex,
    bool? isCustom,
  }) {
    return OdorFacet(
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      colorHex: colorHex ?? this.colorHex,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

class OdorFamily {
  final String name;
  final String? nameAr;
  final String description;
  final int orderValue;
  final String colorHex;
  final List<OdorFacet> odorProfiles;
  final bool isCustom;

  const OdorFamily({
    required this.name,
    this.nameAr,
    this.description = '',
    this.orderValue = 999,
    this.colorHex = '#38BDF8',
    this.odorProfiles = const [],
    this.isCustom = false,
  });

  factory OdorFamily.fromJson(
    Map<String, dynamic> json, {
    bool isCustom = false,
  }) {
    final rawAr = (json['nameAr'] as String?)?.trim();
    final rawProfiles = json['odorProfiles'] as List? ?? const [];
    return OdorFamily(
      name: (json['name'] as String? ?? '').trim(),
      nameAr: (rawAr != null && rawAr.isNotEmpty) ? rawAr : null,
      description: (json['description'] as String? ?? '').trim(),
      orderValue: (json['orderValue'] as num?)?.toInt() ?? 999,
      colorHex: (json['color'] as String? ?? '#38BDF8').trim(),
      odorProfiles: rawProfiles
          .whereType<Map<String, dynamic>>()
          .map((e) => OdorFacet.fromJson(e))
          .where((e) => e.name.isNotEmpty)
          .toList(),
      isCustom: json['isCustom'] as bool? ?? isCustom,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        if (nameAr != null) 'nameAr': nameAr,
        'description': description,
        'orderValue': orderValue,
        'color': colorHex,
        'odorProfiles': odorProfiles.map((e) => e.toJson()).toList(),
        'isCustom': isCustom,
      };

  OdorFamily copyWith({
    String? name,
    String? nameAr,
    String? description,
    int? orderValue,
    String? colorHex,
    List<OdorFacet>? odorProfiles,
    bool? isCustom,
  }) {
    return OdorFamily(
      name: name ?? this.name,
      nameAr: nameAr ?? this.nameAr,
      description: description ?? this.description,
      orderValue: orderValue ?? this.orderValue,
      colorHex: colorHex ?? this.colorHex,
      odorProfiles: odorProfiles ?? this.odorProfiles,
      isCustom: isCustom ?? this.isCustom,
    );
  }
}

/// Persisted selection stored per material in `Materials.odorProfilesJson`.
class MaterialOdorSelection {
  final String family;
  final String colorHex;
  final List<String> profiles;

  const MaterialOdorSelection({
    required this.family,
    required this.colorHex,
    this.profiles = const [],
  });

  factory MaterialOdorSelection.fromJson(Map<String, dynamic> json) {
    return MaterialOdorSelection(
      family: (json['family'] as String? ?? '').trim(),
      colorHex: (json['color'] as String? ?? '#38BDF8').trim(),
      profiles: List<String>.from(json['profiles'] as List? ?? const []),
    );
  }

  Map<String, dynamic> toJson() => {
        'family': family,
        'color': colorHex,
        'profiles': profiles,
      };

  static List<MaterialOdorSelection> decodeList(String rawJson) {
    if (rawJson.trim().isEmpty) return const [];
    try {
      final decoded = jsonDecode(rawJson);
      if (decoded is! List) return const [];
      final out = <MaterialOdorSelection>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          final sel = MaterialOdorSelection.fromJson(item);
          if (sel.family.isNotEmpty) out.add(sel);
        } else if (item is String && item.trim().isNotEmpty) {
          out.add(MaterialOdorSelection(
            family: item.trim(),
            colorHex: '#38BDF8',
          ));
        }
      }
      return out;
    } catch (_) {
      return const [];
    }
  }

  static String encodeList(List<MaterialOdorSelection> selections) {
    return jsonEncode(selections.map((e) => e.toJson()).toList());
  }
}

class FormulaOdorSlice {
  final String family;
  final String colorHex;
  final double weightPercent;
  final List<String> facets;

  const FormulaOdorSlice({
    required this.family,
    required this.colorHex,
    required this.weightPercent,
    required this.facets,
  });
}

/// Computes normalized percentage breakdown across primary odor families
/// weighted by each ingredient's `partsPerThousand`.
List<FormulaOdorSlice> computeFormulaOdorBreakdown(
  Iterable<({double partsPerThousand, String odorProfilesJson})> items,
) {
  final weightsByFamily = <String, double>{};
  final colorsByFamily = <String, String>{};
  final facetsByFamily = <String, Set<String>>{};
  double totalTaggedWeight = 0.0;

  for (final item in items) {
    if (item.partsPerThousand <= 0) continue;
    final selections = MaterialOdorSelection.decodeList(item.odorProfilesJson);
    if (selections.isEmpty) continue;

    final share = item.partsPerThousand / selections.length;
    totalTaggedWeight += item.partsPerThousand;
    for (final sel in selections) {
      weightsByFamily[sel.family] =
          (weightsByFamily[sel.family] ?? 0.0) + share;
      colorsByFamily.putIfAbsent(sel.family, () => sel.colorHex);
      facetsByFamily
          .putIfAbsent(sel.family, () => <String>{})
          .addAll(sel.profiles);
    }
  }

  if (totalTaggedWeight <= 0) return const [];

  final slices = weightsByFamily.entries
      .map(
        (e) => FormulaOdorSlice(
          family: e.key,
          colorHex: colorsByFamily[e.key] ?? '#38BDF8',
          weightPercent: (e.value / totalTaggedWeight) * 100.0,
          facets: (facetsByFamily[e.key] ?? const {}).toList()..sort(),
        ),
      )
      .toList()
    ..sort((a, b) => b.weightPercent.compareTo(a.weightPercent));

  return slices;
}

/// Computes usage statistics of active odor families across stored materials.
({int linkedMaterialsCount, Map<String, int> usageByFamily})
    computeOdorUsageCounts(List<Material> materials) {
  int linkedCount = 0;
  final usageByFamily = <String, int>{};

  for (final m in materials) {
    final sels = MaterialOdorSelection.decodeList(m.odorProfilesJson);
    if (sels.isEmpty) continue;
    linkedCount++;
    for (final s in sels) {
      final key = s.family.toLowerCase();
      usageByFamily[key] = (usageByFamily[key] ?? 0) + 1;
    }
  }
  return (linkedMaterialsCount: linkedCount, usageByFamily: usageByFamily);
}

List<OdorFamily> parseOdorFamiliesJson(String rawJson) {
  final decoded = jsonDecode(rawJson);
  final List<dynamic> listRaw;
  if (decoded is List) {
    listRaw = decoded;
  } else if (decoded is Map<String, dynamic> && decoded['categories'] is List) {
    listRaw = decoded['categories'] as List<dynamic>;
  } else {
    throw const FormatException('Expected a JSON array of odor categories.');
  }

  final list = <OdorFamily>[];
  for (int i = 0; i < listRaw.length; i++) {
    final item = listRaw[i];
    if (item is! Map<String, dynamic>) continue;
    final parsed = OdorFamily.fromJson(item);
    if (parsed.name.isEmpty) continue;
    list.add(
      parsed.orderValue == 999 ? parsed.copyWith(orderValue: i + 1) : parsed,
    );
  }
  if (list.isEmpty && listRaw.isNotEmpty) {
    throw const FormatException('No valid odor category entries found.');
  }
  list.sort((a, b) => a.orderValue.compareTo(b.orderValue));
  return list;
}

/// Merges a base list and a custom list (pure helper preserved for unit tests & imports).
List<OdorFamily> mergeOdorFamilies(
  List<OdorFamily> baseFamilies,
  List<OdorFamily> customFamilies,
) {
  final result = <OdorFamily>[];
  final customByLowerName = <String, OdorFamily>{
    for (final c in customFamilies) c.name.toLowerCase(): c,
  };
  final consumedCustomKeys = <String>{};

  for (final base in baseFamilies) {
    final key = base.name.toLowerCase();
    final customMatch = customByLowerName[key];
    if (customMatch == null) {
      result.add(base);
    } else {
      consumedCustomKeys.add(key);
      final existingFacets =
          base.odorProfiles.map((f) => f.name.toLowerCase()).toSet();
      final appended = customMatch.odorProfiles
          .where((f) => !existingFacets.contains(f.name.toLowerCase()))
          .toList();
      result.add(base.copyWith(
        odorProfiles: [...base.odorProfiles, ...appended],
      ));
    }
  }

  for (final c in customFamilies) {
    if (!consumedCustomKeys.contains(c.name.toLowerCase())) {
      result.add(c);
    }
  }
  return result;
}

final odorTaxonomyFamiliesProvider = FutureProvider.family<List<OdorFamily>,
    ({OdorTaxonomySource source, String localeCode})>(
  (ref, arg) async {
    final raw = await rootBundle
        .loadString(arg.source.assetPathForLocale(arg.localeCode));
    return parseOdorFamiliesJson(raw);
  },
);

/// Manages the user's single active odor categories workspace (`active_odor_categories.json`).
/// Starts completely empty until the user manually creates categories, uploads a JSON file,
/// or explicitly loads one of the optional preset lists.
class ActiveOdorFamiliesNotifier extends Notifier<List<OdorFamily>> {
  @override
  List<OdorFamily> build() {
    Future.microtask(_load);
    return const [];
  }

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'active_odor_categories.json'));
  }

  Future<void> _load() async {
    try {
      final file = await _file();
      if (!await file.exists()) return;
      final content = await file.readAsString();
      final decoded = jsonDecode(content);
      if (decoded is List) {
        final loaded = decoded
            .whereType<Map<String, dynamic>>()
            .map((e) => OdorFamily.fromJson(e))
            .where((e) => e.name.isNotEmpty)
            .toList()
          ..sort((a, b) => a.orderValue.compareTo(b.orderValue));
        state = loaded;
      }
    } catch (_) {
      // Ignore unreadable storage in headless/test contexts.
    }
  }

  Future<void> _persist(List<OdorFamily> next) async {
    try {
      final file = await _file();
      await file.writeAsString(
        jsonEncode(next.map((e) => e.toJson()).toList()),
      );
    } catch (_) {}
  }

  /// Replaces the user's active list from a raw JSON string (uploaded by user).
  Future<({int categories, int profiles})> replaceFromJsonString(
      String rawJson) async {
    final parsed = parseOdorFamiliesJson(rawJson);
    state = parsed;
    await _persist(parsed);
    final profileCount =
        parsed.fold<int>(0, (sum, fam) => sum + fam.odorProfiles.length);
    return (categories: parsed.length, profiles: profileCount);
  }

  /// Replaces the user's active list with one of the bundled preset lists in the chosen language.
  Future<({int categories, int profiles})> loadBundledPreset(
    OdorTaxonomySource source,
    String languageCode,
  ) async {
    final raw = await rootBundle.loadString(source.assetPathForLocale(languageCode));
    return replaceFromJsonString(raw);
  }

  Future<void> clearAll() async {
    state = const [];
    await _persist(const []);
  }

  Future<void> addPrimaryFamily({
    required String name,
    required String colorHex,
    String description = '',
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final idx = state.indexWhere(
      (f) => f.name.toLowerCase() == trimmed.toLowerCase(),
    );
    final next = [...state];
    if (idx >= 0) {
      next[idx] = next[idx].copyWith(
        colorHex: colorHex,
        description: description.trim().isNotEmpty
            ? description.trim()
            : next[idx].description,
      );
    } else {
      final nextOrder = next.isEmpty
          ? 1
          : next.map((e) => e.orderValue).reduce((a, b) => a > b ? a : b) + 1;
      next.add(
        OdorFamily(
          name: trimmed,
          description: description.trim(),
          orderValue: nextOrder,
          colorHex: colorHex,
          odorProfiles: const [],
          isCustom: true,
        ),
      );
    }
    state = next;
    await _persist(next);
  }

  Future<void> updatePrimaryFamily({
    required String originalName,
    required String newName,
    required String colorHex,
    String description = '',
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final idx = state.indexWhere(
      (f) => f.name.toLowerCase() == originalName.toLowerCase(),
    );
    if (idx < 0) return;

    final next = [...state];
    next[idx] = next[idx].copyWith(
      name: trimmed,
      colorHex: colorHex,
      description: description.trim(),
    );
    state = next;
    await _persist(next);
  }

  Future<void> deletePrimaryFamily(String name) async {
    final next = state
        .where((f) => f.name.toLowerCase() != name.toLowerCase())
        .toList();
    state = next;
    await _persist(next);
  }

  Future<void> addSecondaryProfile({
    required String parentFamilyName,
    required String parentColorHex,
    required String name,
    required String colorHex,
    String description = '',
  }) async {
    final trimmedParent = parentFamilyName.trim();
    final trimmedName = name.trim();
    if (trimmedParent.isEmpty || trimmedName.isEmpty) return;

    final idx = state.indexWhere(
      (f) => f.name.toLowerCase() == trimmedParent.toLowerCase(),
    );
    final newFacet = OdorFacet(
      name: trimmedName,
      description: description.trim(),
      colorHex: colorHex,
      isCustom: true,
    );

    final next = [...state];
    if (idx >= 0) {
      final existing = next[idx];
      final withoutDup = existing.odorProfiles
          .where((p) => p.name.toLowerCase() != trimmedName.toLowerCase())
          .toList();
      next[idx] = existing.copyWith(odorProfiles: [...withoutDup, newFacet]);
    } else {
      final nextOrder = next.isEmpty
          ? 1
          : next.map((e) => e.orderValue).reduce((a, b) => a > b ? a : b) + 1;
      next.add(
        OdorFamily(
          name: trimmedParent,
          colorHex: parentColorHex,
          orderValue: nextOrder,
          odorProfiles: [newFacet],
          isCustom: true,
        ),
      );
    }
    state = next;
    await _persist(next);
  }

  Future<void> updateSecondaryProfile({
    required String parentFamilyName,
    required String originalName,
    required String newName,
    required String colorHex,
    String description = '',
  }) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final famIdx = state.indexWhere(
      (f) => f.name.toLowerCase() == parentFamilyName.toLowerCase(),
    );
    if (famIdx < 0) return;

    final fam = state[famIdx];
    final facets = fam.odorProfiles.map((facet) {
      if (facet.name.toLowerCase() != originalName.toLowerCase()) return facet;
      return facet.copyWith(
        name: trimmed,
        colorHex: colorHex,
        description: description.trim(),
      );
    }).toList();

    final next = [...state];
    next[famIdx] = fam.copyWith(odorProfiles: facets);
    state = next;
    await _persist(next);
  }

  Future<void> deleteSecondaryProfile({
    required String parentFamilyName,
    required String name,
  }) async {
    final famIdx = state.indexWhere(
      (f) => f.name.toLowerCase() == parentFamilyName.toLowerCase(),
    );
    if (famIdx < 0) return;

    final fam = state[famIdx];
    final facets = fam.odorProfiles
        .where((p) => p.name.toLowerCase() != name.toLowerCase())
        .toList();
    final next = [...state];
    next[famIdx] = fam.copyWith(odorProfiles: facets);
    state = next;
    await _persist(next);
  }
}

final activeOdorFamiliesProvider =
    NotifierProvider<ActiveOdorFamiliesNotifier, List<OdorFamily>>(
  ActiveOdorFamiliesNotifier.new,
);
