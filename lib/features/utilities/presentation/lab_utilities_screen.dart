import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/biometric_lock_service.dart';
import 'package:perfumery_lab/core/services/lab_backup_service.dart';
import 'package:perfumery_lab/core/services/lab_export_service.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/features/aging/presentation/blotter_timer_screen.dart';
import 'package:perfumery_lab/features/aging/presentation/maceration_helper_screen.dart';
import 'package:perfumery_lab/features/formulas/presentation/accords_library_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/dilution_maker_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/low_stock_shortage_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/widgets/odor_categories_manager_sheet.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'alcohol_gauging_sheet.dart';
import 'ifra_reference_sheet.dart';
import 'lab_web_bridge_screen.dart';
import 'language_settings_screen.dart';
import 'solvent_density_sheet.dart';

class LabUtilitiesScreen extends ConsumerWidget {
  const LabUtilitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final backupService = ref.watch(labBackupServiceProvider);
    final (localeCode, themeMode, biometricLockEnabled) = ref.watch(
      appPreferencesProvider.select(
        (p) => (p.localeCode, p.themeMode, p.biometricLockEnabled),
      ),
    );
    final prefsNotifier = ref.read(appPreferencesProvider.notifier);

    final currentLanguageLabel = kSupportedAppLanguages
        .firstWhere(
          (e) => e.$1 == localeCode,
          orElse: () => kSupportedAppLanguages.first,
        )
        .$2;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
              transitionBetweenRoutes: false,
              backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
              largeTitle: Text(l10n.labUtilitiesTitle),
            ),

            // Section 0: App Preferences (Theme & Language)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                child: Text(
                  l10n.appPreferencesSection,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    LiquidGlass(
                      isContentLayer: true,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      borderRadius: BorderRadius.circular(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                CupertinoIcons.sun_max_fill,
                                size: 18,
                                color: AppColors.accent.resolveFrom(context),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                l10n.appearanceTitle,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.label.resolveFrom(context),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LiquidGlassSegmentedControl<AppThemeMode>(
                            groupValue: themeMode,
                            children: {
                              AppThemeMode.system: _buildThemeLabel(
                                context,
                                l10n.themeSystem,
                                themeMode == AppThemeMode.system,
                              ),
                              AppThemeMode.light: _buildThemeLabel(
                                context,
                                l10n.themeLight,
                                themeMode == AppThemeMode.light,
                              ),
                              AppThemeMode.dark: _buildThemeLabel(
                                context,
                                l10n.themeDark,
                                themeMode == AppThemeMode.dark,
                              ),
                            },
                            onValueChanged: (mode) {
                              if (mode != null) {
                                LabHaptics.selection();
                                prefsNotifier.setThemeMode(mode);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildGroupedTiles(
                      context,
                      [
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.globe,
                          iconColor: AppColors.accent.resolveFrom(context),
                          title: l10n.languageTitle,
                          subtitle: currentLanguageLabel,
                          onTap: () => Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => const LanguageSettingsScreen(),
                            ),
                          ),
                        ),
                        Consumer(
                          builder: (context, ref, _) {
                            final families =
                                ref.watch(activeOdorFamiliesProvider);
                            final subCount = families.fold<int>(
                              0,
                              (sum, f) => sum + f.odorProfiles.length,
                            );
                            return _buildUtilityTile(
                              context,
                              icon: CupertinoIcons.sparkles,
                              iconColor: AppColors.accent.resolveFrom(context),
                              title: l10n.odorManagerTitle,
                              subtitle: families.isEmpty
                                  ? l10n.emptyOdorWorkspaceTitle
                                  : l10n.odorCategoriesSummary(
                                      families.length,
                                      subCount,
                                    ),
                              onTap: () => Navigator.push(
                                context,
                                CupertinoPageRoute(
                                  builder: (_) =>
                                      const OdorCategoriesManagerSheet(),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Section 1: Interactive Calculators
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 6),
                child: Text(
                  l10n.labCalculatorsSection,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildGroupedTiles(
                  context,
                  [
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.flame_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.alcoholGaugingTitle,
                      subtitle: l10n.alcoholGaugingSub,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => const AlcoholGaugingSheet(),
                          ),
                        );
                      },
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.drop_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.solventDensityTitle,
                      subtitle: l10n.solventDensitySub,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => const SolventDensitySheet(),
                          ),
                        );
                      },
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.shield_lefthalf_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.ifraLimitsTitle,
                      subtitle: l10n.ifraLimitsSub,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (_) => const IfraReferenceSheet(),
                          ),
                        );
                      },
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.eyedropper_halffull,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.dilutionMakerTitle,
                      subtitle: l10n.dilutionMakerSub,
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const DilutionMakerScreen(),
                        ),
                      ),
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.tuningfork,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.macerationDilutionTitle,
                      subtitle: l10n.macerationDilutionSub,
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const MacerationHelperScreen(),
                        ),
                      ),
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.timer_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.blotterTimerTitle,
                      subtitle: l10n.blotterTimerSub,
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const BlotterTimerScreen(),
                        ),
                      ),
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.layers_alt_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.savedAccordsLibraryTitle,
                      subtitle: l10n.savedAccordsLibrarySub,
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const AccordsLibraryScreen(),
                        ),
                      ),
                    ),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.wifi,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.wifiBridgeTitle,
                      subtitle: l10n.wifiBridgeSub,
                      onTap: () => Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (_) => const LabWebBridgeScreen(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Section 2: Data & IP Backup (JSON / CSV)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 6),
                child: Text(
                  l10n.formulasBackupsSection,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryLabel.resolveFrom(context),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    _buildGroupedTiles(
                      context,
                      [
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.arrow_down_doc_fill,
                          iconColor: AppColors.accent.resolveFrom(context),
                          title: l10n.backupDatabaseTitle,
                          subtitle: l10n.backupDatabaseSub,
                          onTap: () async {
                            await LabHaptics.selection();
                            await backupService.exportDatabaseBackup();
                          },
                        ),
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.arrow_up_doc_fill,
                          iconColor: AppColors.accent.resolveFrom(context),
                          title: l10n.restoreDatabaseTitle,
                          subtitle: l10n.restoreDatabaseSub,
                          onTap: () async {
                            await LabHaptics.selection();
                            try {
                              final count =
                                  await backupService.importDatabaseBackup();
                              if (context.mounted && count > 0) {
                                _showInfoDialog(
                                  context,
                                  l10n.restoreCompleteTitle,
                                  '$count',
                                );
                                LabHaptics.batchSuccess();
                              }
                            } catch (err) {
                              if (context.mounted) {
                                _showInfoDialog(
                                  context,
                                  l10n.restoreFailedTitle,
                                  l10n.errorPrefix('$err'),
                                );
                              }
                            }
                          },
                        ),
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.table,
                          iconColor: AppColors.accent.resolveFrom(context),
                          title: l10n.exportCsvTitle,
                          subtitle: l10n.exportCsvSub,
                          onTap: () async {
                            await LabHaptics.selection();
                            await backupService.exportMaterialsCsv();
                          },
                        ),
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.doc_chart_fill,
                          iconColor: AppColors.accent.resolveFrom(context),
                          title: l10n.exportExcelTitle,
                          subtitle: l10n.exportExcelSub,
                          onTap: () async {
                            await LabHaptics.selection();
                            await ref
                                .read(labExportServiceProvider)
                                .exportMaterialsExcel();
                          },
                        ),
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.archivebox_fill,
                          iconColor: AppColors.accent.resolveFrom(context),
                          title: l10n.exportZipBackupTitle,
                          subtitle: l10n.exportZipBackupSub,
                          onTap: () async {
                            await LabHaptics.selection();
                            await backupService.exportZipBackup();
                          },
                        ),
                        _buildUtilityTile(
                          context,
                          icon: CupertinoIcons.cart_fill,
                          iconColor: CupertinoColors.systemOrange,
                          title: l10n.lowStockShoppingListTitle,
                          subtitle: l10n.lowStockShoppingListSub,
                          onTap: () => Navigator.push(
                            context,
                            CupertinoPageRoute(
                              builder: (_) => const LowStockShortageScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LiquidGlass(
                      isContentLayer: true,
                      borderRadius: BorderRadius.circular(14),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.lock_shield_fill,
                            size: 20,
                            color: AppColors.accent.resolveFrom(context),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              l10n.biometricAppLockTitle,
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.label.resolveFrom(context),
                              ),
                            ),
                          ),
                          CupertinoSwitch(
                            value: biometricLockEnabled,
                            onChanged: (next) async {
                              if (!next) {
                                await prefsNotifier
                                    .setBiometricLockEnabled(false);
                                return;
                              }
                              final lockReason = l10n.enableBiometricLockReason;
                              final unavailableTitle =
                                  l10n.biometricsUnavailableTitle;
                              final unavailableMsg =
                                  l10n.biometricsUnavailableMsg;
                              final supported = await BiometricLockService
                                  .instance
                                  .isSupported();
                              if (!supported) {
                                if (context.mounted) {
                                  _showInfoDialog(
                                    context,
                                    unavailableTitle,
                                    unavailableMsg,
                                  );
                                }
                                return;
                              }
                              final ok = await BiometricLockService.instance
                                  .authenticate(reason: lockReason);
                              if (ok) {
                                await prefsNotifier
                                    .setBiometricLockEnabled(true);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snap) {
                        final info = snap.data;
                        if (info == null) return const SizedBox.shrink();
                        return Text(
                          'Perfumer Lab v${info.version} (${info.buildNumber})',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.tertiaryLabel.resolveFrom(context),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeLabel(
    BuildContext context,
    String text,
    bool isSelected,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected
              ? LiquidGlassSegmentedControl.selectedTextColor(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  Widget _buildGroupedTiles(BuildContext context, List<Widget> tiles) {
    return LiquidGlass(
      isContentLayer: true,
      padding: EdgeInsets.zero,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0)
              Container(
                height: 0.5,
                margin: const EdgeInsets.symmetric(horizontal: 14),
                color: AppColors.separator
                    .resolveFrom(context)
                    .withValues(alpha: 0.35),
              ),
            tiles[i],
          ],
        ],
      ),
    );
  }

  Widget _buildUtilityTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            SizedBox(
              width: 28,
              child: Center(
                child: Icon(icon, color: iconColor, size: 20),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.label.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryLabel.resolveFrom(context),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 16,
              color: AppColors.tertiaryLabel.resolveFrom(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, String title, String content) {
    final l10n = context.l10n;
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(content),
        ),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.ok),
            onPressed: () => Navigator.pop(ctx),
          ),
        ],
      ),
    );
  }
}
