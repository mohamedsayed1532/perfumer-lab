import 'dart:async';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:perfumery_lab/core/database/demo_seed.dart';
import 'package:perfumery_lab/core/presentation/app_tab_scaffold.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/biometric_lock_service.dart';
import 'package:perfumery_lab/core/services/lab_notification_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';

const bool _kDemoSeed = bool.fromEnvironment('DEMO_SEED');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LiquidGlassWidgets.initialize();
  unawaited(LabNotificationService.instance.init());
  final container = ProviderContainer();
  if (_kDemoSeed) {
    await seedDemoDataIfEmpty(container.read(databaseProvider));
  }
  runApp(
    UncontrolledProviderScope(
      container: container,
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
      home: const _BiometricGate(child: AppTabScaffold()),
    );
  }
}

class _BiometricGate extends ConsumerStatefulWidget {
  final Widget child;
  const _BiometricGate({required this.child});

  @override
  ConsumerState<_BiometricGate> createState() => _BiometricGateState();
}

class _BiometricGateState extends ConsumerState<_BiometricGate> {
  bool _unlocked = false;
  bool _prompting = false;

  Future<void> _unlock() async {
    if (_prompting) return;
    setState(() => _prompting = true);
    final ok = await BiometricLockService.instance.authenticate(
      reason: 'Unlock Perfumer Lab',
    );
    if (mounted) {
      setState(() {
        _prompting = false;
        if (ok) _unlocked = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lockEnabled = ref.watch(appPreferencesProvider).biometricLockEnabled;
    if (!lockEnabled || _unlocked) return widget.child;

    return CupertinoPageScaffold(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.lock_shield_fill,
                size: 56,
                color: AppColors.accent.resolveFrom(context),
              ),
              const SizedBox(height: 16),
              const Text(
                'Perfumer Lab Locked',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 18),
              CupertinoButton.filled(
                onPressed: _prompting ? null : _unlock,
                child: const Text('Unlock with Biometrics'),
              ),
            ],
          ),
        ),
      ),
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
