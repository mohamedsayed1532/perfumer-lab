import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';

class LanguageSettingsScreen extends ConsumerWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currentCode = ref.watch(appPreferencesProvider).localeCode;
    final accent = AppColors.accent.resolveFrom(context);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(l10n.languageTitle),
        ),
        child: SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            itemCount: kSupportedAppLanguages.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final (code, nativeLabel) = kSupportedAppLanguages[index];
              final isSelected = code == currentCode;

              return Semantics(
                button: true,
                selected: isSelected,
                label: nativeLabel,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    LabHaptics.selection();
                    ref
                        .read(appPreferencesProvider.notifier)
                        .setLocaleCode(code);
                  },
                  child: LiquidGlass(
                    borderRadius: BorderRadius.circular(14),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 36),
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: (isSelected
                                      ? accent
                                      : AppColors.secondaryLabel
                                          .resolveFrom(context))
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              code.toUpperCase(),
                              style: AppTypography.caption1(context).copyWith(
                                fontWeight: FontWeight.w700,
                                color: isSelected
                                    ? accent
                                    : AppColors.secondaryLabel
                                        .resolveFrom(context),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              nativeLabel,
                              style: AppTypography.body(context).copyWith(
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: AppColors.label.resolveFrom(context),
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              CupertinoIcons.checkmark_alt,
                              color: accent,
                              size: 20,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
