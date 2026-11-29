import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/lab_backup_service.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/features/materials/presentation/widgets/odor_categories_manager_sheet.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'alcohol_gauging_sheet.dart';
import 'ifra_reference_sheet.dart';
import 'solvent_density_sheet.dart';

class LabUtilitiesScreen extends ConsumerWidget {
  const LabUtilitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final backupService = ref.watch(labBackupServiceProvider);
    final prefs = ref.watch(appPreferencesProvider);
    final prefsNotifier = ref.read(appPreferencesProvider.notifier);

    final currentLanguageLabel = kSupportedAppLanguages
        .firstWhere(
          (e) => e.$1 == prefs.localeCode,
          orElse: () => kSupportedAppLanguages.first,
        )
        .$2;

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        child: CustomScrollView(
          slivers: [
            CupertinoSliverNavigationBar(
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
                          SizedBox(
                            width: double.infinity,
                            child: CupertinoSlidingSegmentedControl<
                                AppThemeMode>(
                              groupValue: prefs.themeMode,
                              thumbColor: AppColors.accent.resolveFrom(context),
                              backgroundColor: AppColors.recessedWell
                                  .resolveFrom(context),
                              children: {
                                AppThemeMode.system: _buildThemeLabel(
                                  context,
                                  l10n.themeSystem,
                                  prefs.themeMode == AppThemeMode.system,
                                ),
                                AppThemeMode.light: _buildThemeLabel(
                                  context,
                                  l10n.themeLight,
                                  prefs.themeMode == AppThemeMode.light,
                                ),
                                AppThemeMode.dark: _buildThemeLabel(
                                  context,
                                  l10n.themeDark,
                                  prefs.themeMode == AppThemeMode.dark,
                                ),
                              },
                              onValueChanged: (mode) {
                                if (mode != null) {
                                  LabHaptics.selection();
                                  prefsNotifier.setThemeMode(mode);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.globe,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.languageTitle,
                      subtitle: currentLanguageLabel,
                      onTap: () => _showLanguagePicker(
                        context,
                        prefs.localeCode,
                        prefsNotifier,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Consumer(
                      builder: (context, ref, _) {
                        final families = ref.watch(activeOdorFamiliesProvider);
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
                          onTap: () => showCupertinoModalPopup<void>(
                            context: context,
                            builder: (_) => const OdorCategoriesManagerSheet(),
                          ),
                        );
                      },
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
                child: Column(
                  children: [
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.flame_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.alcoholGaugingTitle,
                      subtitle: l10n.alcoholGaugingSub,
                      onTap: () {
                        showCupertinoModalPopup(
                          context: context,
                          builder: (_) => const AlcoholGaugingSheet(),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.drop_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.solventDensityTitle,
                      subtitle: l10n.solventDensitySub,
                      onTap: () {
                        showCupertinoModalPopup(
                          context: context,
                          builder: (_) => const SolventDensitySheet(),
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.shield_lefthalf_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.ifraLimitsTitle,
                      subtitle: l10n.ifraLimitsSub,
                      onTap: () {
                        showCupertinoModalPopup(
                          context: context,
                          builder: (_) => const IfraReferenceSheet(),
                        );
                      },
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
                    const SizedBox(height: 10),
                    _buildUtilityTile(
                      context,
                      icon: CupertinoIcons.arrow_up_doc_fill,
                      iconColor: AppColors.accent.resolveFrom(context),
                      title: l10n.restoreDatabaseTitle,
                      subtitle: l10n.restoreDatabaseSub,
                      onTap: () async {
                        await LabHaptics.selection();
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
                      },
                    ),
                    const SizedBox(height: 10),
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
              ? AppColors.onAccent(context)
              : AppColors.label.resolveFrom(context),
        ),
      ),
    );
  }

  void _showLanguagePicker(
    BuildContext context,
    String currentCode,
    AppPreferencesNotifier notifier,
  ) {
    final l10n = context.l10n;
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(l10n.languageTitle),
        actions: kSupportedAppLanguages
            .map(
              (lang) => CupertinoActionSheetAction(
                onPressed: () {
                  LabHaptics.selection();
                  notifier.setLocaleCode(lang.$1);
                  Navigator.pop(ctx);
                },
                child: Text(
                  lang.$1 == currentCode ? '${lang.$2} ✓' : lang.$2,
                  style: TextStyle(
                    fontWeight: lang.$1 == currentCode
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            )
            .toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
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
      onTap: onTap,
      child: LiquidGlass(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        borderRadius: BorderRadius.circular(16),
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
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.label.resolveFrom(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.5,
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
