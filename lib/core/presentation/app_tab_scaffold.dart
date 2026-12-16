import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/formulas/presentation/create_formula_sheet.dart';
import 'package:perfumery_lab/features/formulas/presentation/formulas_list_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/create_material_sheet.dart';
import 'package:perfumery_lab/features/materials/presentation/materials_list_screen.dart';
import 'package:perfumery_lab/features/ready_oils/presentation/ready_oils_screen.dart';
import 'package:perfumery_lab/features/costing/presentation/costing_dashboard_screen.dart';
import 'package:perfumery_lab/features/aging/presentation/aging_dashboard_screen.dart';
import 'package:perfumery_lab/features/utilities/presentation/lab_utilities_screen.dart';

class AppTabScaffold extends StatefulWidget {
  const AppTabScaffold({super.key});

  @override
  State<AppTabScaffold> createState() => _AppTabScaffoldState();
}

class _AppTabScaffoldState extends State<AppTabScaffold> {
  int _currentIndex = 0;
  final List<bool> _visited = [true, false, false, false, false, false];

  static const List<Widget> _screens = [
    FormulasListScreen(),
    MaterialsListScreen(),
    ReadyOilsScreen(),
    CostingDashboardScreen(),
    AgingDashboardScreen(),
    LabUtilitiesScreen(),
  ];

  static const List<_TabItemData> _tabs = [
    _TabItemData(
      keyName: 'Formulas',
      icon: CupertinoIcons.lab_flask,
      activeIcon: CupertinoIcons.lab_flask_solid,
    ),
    _TabItemData(
      keyName: 'Materials',
      icon: CupertinoIcons.circle_grid_hex,
      activeIcon: CupertinoIcons.circle_grid_hex_fill,
    ),
    _TabItemData(
      keyName: 'Ready Oils',
      icon: CupertinoIcons.drop,
      activeIcon: CupertinoIcons.drop_fill,
    ),
    _TabItemData(
      keyName: 'Costing',
      icon: CupertinoIcons.tag,
      activeIcon: CupertinoIcons.tag_fill,
    ),
    _TabItemData(
      keyName: 'Aging',
      icon: CupertinoIcons.hourglass,
      activeIcon: CupertinoIcons.hourglass_bottomhalf_fill,
    ),
    _TabItemData(
      keyName: 'Utilities',
      icon: CupertinoIcons.slider_horizontal_3,
      activeIcon: CupertinoIcons.slider_horizontal_below_rectangle,
    ),
  ];

  String _labelForTab(BuildContext context, int index) {
    final l10n = context.l10n;
    return switch (index) {
      0 => l10n.tabFormulas,
      1 => l10n.tabMaterials,
      2 => l10n.tabReadyOils,
      3 => l10n.tabCosting,
      4 => l10n.tabAging,
      _ => l10n.tabUtilities,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.brightnessOf(context) == Brightness.dark;

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      child: Stack(
        children: [
          // Screen content with lazy-mounted IndexedStack and paused background tickers
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: List.generate(_screens.length, (i) {
                if (!_visited[i]) return const SizedBox.shrink();
                return TickerMode(
                  enabled: _currentIndex == i,
                  child: _screens[i],
                );
              }),
            ),
          ),

          // Floating Liquid Glass Pill Tab Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: _buildBottomBar(context, isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    bool isDark,
  ) {
    final activeColor = AppColors.accent.resolveFrom(context);
    final inactiveColor = AppColors.secondaryLabel.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 10, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GlassTabBar.bottom(
              selectedIndex: _currentIndex,
              onTabSelected: (index) {
                if (_currentIndex != index) {
                  LabHaptics.selection();
                  setState(() {
                    _currentIndex = index;
                    _visited[index] = true;
                  });
                }
              },
              horizontalPadding: 0,
              verticalPadding: 4,
              barHeight: 60,
              spacing: 1,
              tabPadding: const EdgeInsets.symmetric(horizontal: 2),
              iconSize: 19,
              labelFontSize: 9.5,
              selectedIconColor: activeColor,
              unselectedIconColor: inactiveColor,
              selectedLabelColor: activeColor,
              unselectedLabelColor: inactiveColor,
              quality: GlassQuality.standard,
              enableBlend: false,
              settings: LiquidGlassSettings(
                blur: 18,
                glassColor: isDark
                    ? const Color(0x470E182B)
                    : const Color(0x70FFFFFF),
                specularSharpness: GlassSpecularSharpness.medium,
              ),
              tabs: List.generate(_tabs.length, (index) {
                final tab = _tabs[index];
                final label = _labelForTab(context, index);
                return GlassTab(
                  icon: KeyedSubtree(
                    key: ValueKey('tab_${tab.keyName}'),
                    child: Icon(tab.icon),
                  ),
                  activeIcon: Icon(tab.activeIcon),
                  label: label,
                );
              }),
            ),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: context.l10n.newFormula,
            child: GestureDetector(
              key: const ValueKey('satellite_quick_add'),
              onTap: () {
                LabHaptics.selection();
                _openQuickCreateMenu(context);
              },
              child: LiquidGlass(
                useShader: true,
                blurSigma: 20,
                borderRadius: BorderRadius.circular(24),
                backgroundColor: isDark
                    ? const Color(0x4D1A1206)
                    : const Color(0x88FFFBF2),
                padding: EdgeInsets.zero,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    CupertinoIcons.plus,
                    size: 22,
                    color: activeColor,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openQuickCreateMenu(BuildContext context) {
    final l10n = context.l10n;
    showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                CupertinoPageRoute(builder: (_) => const CreateFormulaSheet()),
              );
            },
            child: Text(l10n.newFormula),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.push(
                context,
                CupertinoPageRoute(builder: (_) => const CreateMaterialSheet()),
              );
            },
            child: Text(l10n.newMaterial),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: Text(l10n.cancel),
        ),
      ),
    );
  }
}

class _TabItemData {
  final String keyName;
  final IconData icon;
  final IconData activeIcon;

  const _TabItemData({
    required this.keyName,
    required this.icon,
    required this.activeIcon,
  });
}
