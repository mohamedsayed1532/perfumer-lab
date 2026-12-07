import 'dart:convert';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/l10n/app_localizations.dart';
import 'package:perfumery_lab/core/services/app_preferences_service.dart';
import 'package:perfumery_lab/core/services/ifra_catalog_service.dart';
import 'package:perfumery_lab/core/services/odor_catalog_service.dart';
import 'package:perfumery_lab/core/services/pricing_service.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/app_typography.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/utilities/presentation/ifra_reference_sheet.dart';
import '../data/materials_repository.dart';
import 'create_material_sheet.dart';

class MaterialDetailSheet extends ConsumerWidget {
  final Material material;
  const MaterialDetailSheet({super.key, required this.material});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final currencyCode = ref.watch(
      appPreferencesProvider.select((p) => p.pricingDefaults.currencyCode),
    );
    const pricing = PricingService();
    final currencySymbol = pricing.currencySymbolFor(currencyCode).trim();
    IconData noteIcon;
    Color noteColor;
    String noteLabel;
    switch (material.pyramidNote.toLowerCase()) {
      case 'top':
        noteIcon = CupertinoIcons.triangle;
        noteColor = CupertinoColors.systemYellow;
        noteLabel = l10n.topNote;
        break;
      case 'heart':
        noteIcon = CupertinoIcons.heart_fill;
        noteColor = CupertinoColors.systemPink;
        noteLabel = l10n.heartNote;
        break;
      case 'base':
      default:
        noteIcon = CupertinoIcons.triangle_fill;
        noteColor = CupertinoColors.systemPurple;
        noteLabel = l10n.baseNote;
        break;
    }

    List<String> pictograms = [];
    if (material.hazardPictogramsJson.isNotEmpty) {
      try {
        pictograms = List<String>.from(
            jsonDecode(material.hazardPictogramsJson) as List);
      } catch (_) {}
    }

    final odorSelections =
        MaterialOdorSelection.decodeList(material.odorProfilesJson);

    return LiquidGlassBackground(
      child: CupertinoPageScaffold(
        backgroundColor: CupertinoColors.transparent,
        navigationBar: CupertinoNavigationBar(
          backgroundColor: AppColors.liquidGlassBg.resolveFrom(context),
          middle: Text(material.name, style: AppTypography.headline(context)),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.done),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            Navigator.pop(context);
            showCupertinoModalPopup(
              context: context,
              builder: (ctx) => CreateMaterialSheet(existing: material),
            );
          },
          child: Text(
            l10n.edit,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          children: [
            // Header Hero Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.secondarySystemGroupedBackground
                    .resolveFrom(context),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: noteColor.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                      child: Icon(noteIcon, size: 28, color: noteColor),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          material.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: noteColor.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                noteLabel,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: noteColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (material.casNumber != null)
                              Text(
                                'CAS: ${material.casNumber}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryLabel
                                      .resolveFrom(context),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Organ & Dilution Specifications
            _buildSectionHeader(context, l10n.dilutionProperties),
            _buildGroupedCard(context, [
              _buildDetailRow(
                context,
                l10n.dilutionRatio,
                material.defaultSolvent == null ||
                        material.defaultSolvent == 'Neat (100%)'
                    ? '\u200E${material.dilutionPercent.toStringAsFixed(0)}% (Neat)'
                    : '\u200E${material.dilutionPercent.toStringAsFixed(0)}% in ${material.defaultSolvent}',
              ),
              _buildDivider(context),
              _buildDetailRow(
                context,
                l10n.odorIntensity,
                '\u200E${material.intensity} / 5',
              ),
              if (material.odorLife != null &&
                  material.odorLife!.trim().isNotEmpty) ...[
                _buildDivider(context),
                _buildDetailRow(
                  context,
                  l10n.odorLifeBlotter,
                  material.odorLife!,
                ),
              ],
              if (material.density != null) ...[
                _buildDivider(context),
                _buildDetailRow(
                  context,
                  l10n.specificGravity,
                  '\u200E${material.density!.toStringAsFixed(4)} g/ml',
                ),
              ],
              if (material.idealMaxPercent != null) ...[
                _buildDivider(context),
                _buildDetailRow(
                  context,
                  l10n.ifraMaxUsage,
                  '${material.idealMaxPercent!.toStringAsFixed(2)}%',
                ),
              ],
            ]),
            const SizedBox(height: 20),

            // Stock & Cost
            _buildSectionHeader(context, l10n.inventoryCosts),
            _buildGroupedCard(context, [
              _buildDetailRow(
                context,
                l10n.currentStock,
                '\u200E${material.stockGrams.toStringAsFixed(1)} g',
                valueColor: material.stockGrams > 0
                    ? CupertinoColors.systemGreen
                    : CupertinoColors.systemRed,
                isBold: true,
              ),
              if (material.costPerGram > 0) ...[
                _buildDivider(context),
                _buildDetailRow(
                  context,
                  l10n.costPerGramWithCurrency(currencySymbol),
                  '${pricing.formatMoney(material.costPerGram, currencyCode)} / ${l10n.gramUnitShort}',
                ),
                _buildDivider(context),
                _buildDetailRow(
                  context,
                  l10n.inventoryValue,
                  pricing.formatMoney(
                    material.stockGrams * material.costPerGram,
                    currencyCode,
                  ),
                ),
              ],
            ]),
            const SizedBox(height: 20),

            // Botanical / Chemical Nomenclature
            if (odorSelections.isNotEmpty) ...[
              _buildSectionHeader(context, l10n.odorProfilesSection),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondarySystemGroupedBackground
                      .resolveFrom(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: odorSelections.map((sel) {
                    final c = parseOdorColor(sel.colorHex);
                    final label = sel.profiles.isEmpty
                        ? sel.family
                        : '${sel.family}: ${sel.profiles.join(', ')}';
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: c.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: c.withValues(alpha: 0.55), width: 0.8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: c,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.label.resolveFrom(context),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 20),
            ],

            if (material.botanicalName != null ||
                material.iupacName != null) ...[
              _buildSectionHeader(context, l10n.nomenclature),
              _buildGroupedCard(context, [
                if (material.botanicalName != null) ...[
                  _buildDetailRow(
                    context,
                    l10n.botanicalNameLabel,
                    material.botanicalName!,
                  ),
                ],
                if (material.botanicalName != null &&
                    material.iupacName != null)
                  _buildDivider(context),
                if (material.iupacName != null) ...[
                  _buildDetailRow(
                    context,
                    l10n.iupacNameLabel,
                    material.iupacName!,
                  ),
                ],
              ]),
              const SizedBox(height: 20),
            ],

            // Notes / Description
            if (material.description != null &&
                material.description!.trim().isNotEmpty) ...[
              _buildSectionHeader(context, l10n.perfumerNotesSection),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.secondarySystemGroupedBackground
                      .resolveFrom(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  material.description!,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.4,
                    color: AppColors.label.resolveFrom(context),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // GHS Hazards
            if (pictograms.isNotEmpty) ...[
              _buildSectionHeader(context, l10n.safetyClassification),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.secondarySystemGroupedBackground
                      .resolveFrom(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: pictograms
                      .map(
                        (pic) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: CupertinoColors.systemRed
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: CupertinoColors.systemRed
                                  .withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                CupertinoIcons.exclamationmark_triangle_fill,
                                size: 14,
                                color: CupertinoColors.systemRed,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _localizedGhsLabel(l10n, pic),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: CupertinoColors.systemRed,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // IFRA 51st Amendment Auto-Resolved Profile
            ..._buildIfraProfileSection(context, ref),

            // Actions: Edit and Delete
            LiquidGlassButton(
              style: LiquidGlassButtonStyle.secondary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              borderRadius: BorderRadius.circular(14),
              onPressed: () {
                Navigator.pop(context);
                showCupertinoModalPopup(
                  context: context,
                  builder: (ctx) => CreateMaterialSheet(existing: material),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(CupertinoIcons.pencil, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.editMaterialInfo,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LiquidGlassButton(
              style: LiquidGlassButtonStyle.destructive,
              padding: const EdgeInsets.symmetric(vertical: 14),
              borderRadius: BorderRadius.circular(14),
              onPressed: () => _confirmDelete(context, ref),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(CupertinoIcons.trash, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    l10n.deleteMaterial,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      ),
    );
  }

  List<Widget> _buildIfraProfileSection(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(ifraCatalogProvider).value;
    if (catalog == null) return const [];

    final std = catalog.findStandardForMaterial(
      casNumber: material.casNumber,
      name: material.name,
    );
    final ncs = catalog.findNcsForMaterial(
      casNumber: material.casNumber,
      name: material.name,
    );

    if (std == null && ncs == null) return const [];

    final l10n = context.l10n;
    return [
      _buildSectionHeader(context, l10n.ifraProfileSection),
      if (std != null)
        GestureDetector(
          onTap: () {
            showCupertinoModalPopup(
              context: context,
              builder: (_) => IfraStandardDetailSheet(standard: std),
            );
          },
          child: _buildGroupedCard(context, [
            _buildDetailRow(
              context,
              'Standard (${std.key})',
              'Amdt ${std.amendment} · ${std.type.replaceAll('_', ' / ')}',
              valueColor: std.type == 'PROHIBITION'
                  ? CupertinoColors.systemRed
                  : AppColors.accentInk.resolveFrom(context),
              isBold: true,
            ),
            _buildDivider(context),
            _buildDetailRow(
              context,
              'Cat 4 (Fine Fragrance)',
              std.displayLimitFor('Cat 4'),
              valueColor: std.type == 'PROHIBITION'
                  ? CupertinoColors.systemRed
                  : AppColors.naturalGreen.resolveFrom(context),
              isBold: true,
            ),
            _buildDivider(context),
            _buildDetailRow(
              context,
              'Cat 5A · Cat 9 · Cat 12',
              '${std.displayLimitFor('Cat 5A')} · ${std.displayLimitFor('Cat 9')} · ${std.displayLimitFor('Cat 12')}',
            ),
            if (std.endpoint.isNotEmpty) ...[
              _buildDivider(context),
              _buildDetailRow(context, l10n.riskEndpoint, std.endpoint),
            ],
            _buildDivider(context),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.viewAll18Ifra,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent.resolveFrom(context),
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_forward,
                    size: 14,
                    color: AppColors.accent.resolveFrom(context),
                  ),
                ],
              ),
            ),
          ]),
        ),
      if (ncs != null) ...[
        if (std != null) const SizedBox(height: 12),
        GestureDetector(
          onTap: () {
            showCupertinoModalPopup(
              context: context,
              builder: (_) => IfraNcsDetailSheet(ncs: ncs),
            );
          },
          child: _buildGroupedCard(context, [
            _buildDetailRow(
              context,
              l10n.naturalExtractNcs,
              ncs.name,
              valueColor: AppColors.naturalGreen.resolveFrom(context),
              isBold: true,
            ),
            _buildDivider(context),
            _buildDetailRow(
              context,
              l10n.regulatedConstituents,
              '${ncs.constituents.length}',
            ),
          ]),
        ),
      ],
      const SizedBox(height: 24),
    ];
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    showCupertinoDialog(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: Text(l10n.deleteMaterialTitle(material.name)),
        content: Text(l10n.deleteMaterialMsg),
        actions: [
          CupertinoDialogAction(
            child: Text(l10n.cancel),
            onPressed: () => Navigator.pop(ctx),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: Text(l10n.delete),
            onPressed: () async {
              Navigator.pop(ctx);
              final repo = ref.read(materialsRepositoryProvider);
              try {
                await repo.deleteMaterial(material.id);
              } catch (err) {
                if (context.mounted) {
                  showCupertinoDialog<void>(
                    context: context,
                    builder: (errCtx) => CupertinoAlertDialog(
                      title: Text(l10n.deleteMaterial),
                      content: Text(l10n.errorPrefix('$err')),
                      actions: [
                        CupertinoDialogAction(
                          child: Text(l10n.ok),
                          onPressed: () => Navigator.pop(errCtx),
                        ),
                      ],
                    ),
                  );
                }
                return;
              }
              await LabHaptics.batchSuccess();
              if (context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: AppColors.accent.resolveFrom(context).withValues(alpha: 0.85),
        ),
      ),
    );
  }

  Widget _buildGroupedCard(BuildContext context, List<Widget> children) {
    return LiquidGlass(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    final isLatin =
        value.isNotEmpty && !RegExp(r'[\u0600-\u06FF]').hasMatch(value);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                color: AppColors.secondaryLabel.resolveFrom(context),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.end,
              textDirection: isLatin ? TextDirection.ltr : null,
              style: TextStyle(
                fontSize: 15,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w500,
                color: valueColor ?? AppColors.label.resolveFrom(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _localizedGhsLabel(AppLocalizations l10n, String code) {
    return switch (code.toLowerCase().trim()) {
      'flammable' => l10n.ghsFlammable,
      'irritant' => l10n.ghsIrritant,
      'toxic' => l10n.ghsToxic,
      'corrosive' => l10n.ghsCorrosive,
      'environmental' || 'environment' => l10n.ghsEnvironmental,
      'health_hazard' || 'health hazard' => l10n.ghsHealthHazard,
      'oxidizer' => l10n.ghsOxidizer,
      'explosive' => l10n.ghsExplosive,
      'compressed_gas' || 'compressed gas' => l10n.ghsCompressedGas,
      _ => code.replaceAll('_', ' ').toUpperCase(),
    };
  }

  Widget _buildDivider(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16),
      height: 0.5,
      color: AppColors.separator.resolveFrom(context),
    );
  }
}
