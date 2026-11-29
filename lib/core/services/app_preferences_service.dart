import 'dart:convert';
import 'dart:io';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

enum AppThemeMode { system, light, dark }

const List<(String code, String nativeLabel)> kSupportedAppLanguages = [
  ('en', 'English'),
  ('ar', 'العربية'),
  ('fr', 'Français'),
  ('it', 'Italiano'),
];

const List<String> kSupportedOdorTaxonomies = [
  'givudan',
  'perfumersworld',
  'scentree',
];

class AppPreferences {
  final AppThemeMode themeMode;
  final String localeCode;
  final String odorTaxonomy;

  const AppPreferences({
    this.themeMode = AppThemeMode.dark,
    this.localeCode = 'en',
    this.odorTaxonomy = 'givudan',
  });

  Locale get locale => Locale(localeCode);

  AppPreferences copyWith({
    AppThemeMode? themeMode,
    String? localeCode,
    String? odorTaxonomy,
  }) {
    return AppPreferences(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      odorTaxonomy: odorTaxonomy ?? this.odorTaxonomy,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'localeCode': localeCode,
        'odorTaxonomy': odorTaxonomy,
      };

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = AppThemeMode.values.firstWhere(
      (e) => e.name == modeName,
      orElse: () => AppThemeMode.dark,
    );
    final code = json['localeCode'] as String? ?? 'en';
    final validCode =
        kSupportedAppLanguages.any((l) => l.$1 == code) ? code : 'en';
    final tax = json['odorTaxonomy'] as String? ?? 'givudan';
    final validTax =
        kSupportedOdorTaxonomies.contains(tax) ? tax : 'givudan';
    return AppPreferences(
      themeMode: mode,
      localeCode: validCode,
      odorTaxonomy: validTax,
    );
  }
}

class AppPreferencesNotifier extends Notifier<AppPreferences> {
  @override
  AppPreferences build() {
    Future.microtask(_load);
    return const AppPreferences();
  }

  Future<File> _prefsFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File(p.join(dir.path, 'app_prefs.json'));
  }

  Future<void> _load() async {
    try {
      final file = await _prefsFile();
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is Map<String, dynamic>) {
        state = AppPreferences.fromJson(decoded);
      }
    } catch (_) {
      // Ignore corrupt or unavailable storage in headless/test contexts.
    }
  }

  Future<void> _persist(AppPreferences next) async {
    try {
      final file = await _prefsFile();
      await file.writeAsString(jsonEncode(next.toJson()));
    } catch (_) {}
  }

  Future<void> setThemeMode(AppThemeMode mode) async {
    final next = state.copyWith(themeMode: mode);
    state = next;
    await _persist(next);
  }

  Future<void> setLocaleCode(String code) async {
    final valid = kSupportedAppLanguages.any((l) => l.$1 == code) ? code : 'en';
    final next = state.copyWith(localeCode: valid);
    state = next;
    await _persist(next);
  }

  Future<void> setOdorTaxonomy(String taxonomy) async {
    final valid =
        kSupportedOdorTaxonomies.contains(taxonomy) ? taxonomy : 'givudan';
    final next = state.copyWith(odorTaxonomy: valid);
    state = next;
    await _persist(next);
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
  AppPreferencesNotifier.new,
);
