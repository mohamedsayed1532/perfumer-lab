import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:perfumery_lab/core/presentation/app_tab_scaffold.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  runApp(
    ProviderScope(
      child: LiquidGlassWidgets.wrap(
        brightnessResolver: (context) => CupertinoTheme.brightnessOf(context),
        child: const PerfumeryLabApp(),
      ),
    ),
  );
}

class PerfumeryLabApp extends ConsumerWidget {
  const PerfumeryLabApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appPreferencesProvider);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final effectiveBrightness = switch (prefs.themeMode) {
      AppThemeMode.system => platformBrightness,
      AppThemeMode.light => Brightness.light,
      AppThemeMode.dark => Brightness.dark,
    };

    return CupertinoApp(
      title: 'Perfumer Lab',
      debugShowCheckedModeBanner: false,
      locale: prefs.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        _CupertinoUiLocalizationsDelegate(),
      ],
      theme: CupertinoThemeData(
        brightness: effectiveBrightness,
        primaryColor: AppColors.accent,
        scaffoldBackgroundColor: AppColors.systemBackground,
        barBackgroundColor: AppColors.liquidGlassBg,
        textTheme: const CupertinoTextThemeData(
          primaryColor: AppColors.label,
        ),
      ),
      home: const AppTabScaffold(),
    );
  }
}

/// Bridges `package:cupertino_ui`'s [CupertinoLocalizations] for all app locales
/// (`en`, `ar`, `fr`, `it`), avoiding `DefaultCupertinoLocalizations.delegate`'s
/// `en`-only check.
class _CupertinoUiLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const _CupertinoUiLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      DefaultCupertinoLocalizations.load(locale);

  @override
  bool shouldReload(_CupertinoUiLocalizationsDelegate old) => false;
}
