import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/theme/glass_popover_menu.dart';
import 'package:perfumery_lab/core/theme/lab_motion.dart';
import 'package:perfumery_lab/core/theme/liquid_glass.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/formulas/presentation/create_formula_sheet.dart';
import 'package:perfumery_lab/features/formulas/presentation/formulas_list_screen.dart';
import 'package:perfumery_lab/features/materials/presentation/create_material_sheet.dart';
import 'package:perfumery_lab/features/materials/presentation/materials_list_screen.dart';
import 'package:perfumery_lab/features/ready_oils/presentation/create_or_edit_ready_oil_sheet.dart';
import 'package:perfumery_lab/features/ready_oils/presentation/ready_oils_screen.dart';
import 'package:perfumery_lab/features/costing/presentation/costing_dashboard_screen.dart';
import 'package:perfumery_lab/features/aging/presentation/aging_dashboard_screen.dart';
import 'package:perfumery_lab/features/utilities/presentation/lab_utilities_screen.dart';

class AppTabScaffold extends StatefulWidget {
  const AppTabScaffold({super.key});

  @override
  State<AppTabScaffold> createState() => _AppTabScaffoldState();
}

class _AppTabScaffoldState extends State<AppTabScaffold>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final List<bool> _visited = [true, false, false, false, false, false];
  final GlobalKey _moreTabKey = GlobalKey();
  final GlobalKey _moreActiveTabKey = GlobalKey();
  final GlobalKey _quickAddKey = GlobalKey();
  late final AnimationController _tabFadeController;
  late final CurvedAnimation _tabFadeAnimation;

  @override
  void initState() {
    super.initState();
    _tabFadeController = AnimationController(
      vsync: this,
      duration: LabMotion.tab,
      value: 1.0,
    );
    _tabFadeAnimation = CurvedAnimation(
      parent: _tabFadeController,
      curve: LabMotion.curve,
    );
  }

  @override
  void dispose() {
    _tabFadeAnimation.dispose();
    _tabFadeController.dispose();
    super.dispose();
  }

  void _selectTabIndex(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
      _visited[index] = true;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _tabFadeController.value = 1.0;
    } else {
      _tabFadeController.forward(from: 0.45);
    }
  }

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
            child: FadeTransition(
              key: const ValueKey('tab_fade_transition'),
              opacity: _tabFadeAnimation,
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
          ),

          // Subtle scroll-edge gradient fade beneath the floating Liquid Glass dock
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Container(
                height: 112,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? const [
                            Color(0x0006070B),
                            Color(0x9906070B),
                            Color(0xEB06070B),
                          ]
                        : const [
                            Color(0x00EBF0F7),
                            Color(0x99EBF0F7),
                            Color(0xEBEBF0F7),
                          ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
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

  Widget _buildBottomBar(BuildContext context, bool isDark) {
    final activeColor = AppColors.accent.resolveFrom(context);
    final inactiveColor = AppColors.secondaryLabel.resolveFrom(context);
    final selectedDockIndex = _currentIndex <= 2 ? _currentIndex : 3;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: GlassTabBar.bottom(
              selectedIndex: selectedDockIndex,
              onTabSelected: (index) {
                LabHaptics.selection();
                if (index == 3) {
                  _openMoreTabsSheet(context);
                  return;
                }
                _selectTabIndex(index);
              },
              horizontalPadding: 6,
              verticalPadding: 4,
              barHeight: 60,
              spacing: 4,
              tabPadding: const EdgeInsets.symmetric(horizontal: 4),
              iconSize: 20,
              labelFontSize: 10.5,
              selectedIconColor: activeColor,
              unselectedIconColor: inactiveColor,
              selectedLabelColor: activeColor,
              unselectedLabelColor: inactiveColor,
              indicatorColor: isDark
                  ? const Color(0x38F59E0B)
                  : const Color(0x2EB45309),
              quality: GlassQuality.standard,
              enableBlend: false,
              settings: LiquidGlassSettings(
                blur: 18,
                glassColor: isDark
                    ? const Color(0x3616243D)
                    : const Color(0x6BFFFFFF),
                specularSharpness: GlassSpecularSharpness.medium,
              ),
              tabs: [
                for (var i = 0; i < 3; i++)
                  GlassTab(
                    icon: KeyedSubtree(
                      key: ValueKey('tab_${_tabs[i].keyName}'),
                      child: Icon(_tabs[i].icon),
                    ),
                    activeIcon: Icon(_tabs[i].activeIcon),
                    label: _labelForTab(context, i),
                  ),
                GlassTab(
                  icon: KeyedSubtree(
                    key: const ValueKey('tab_More'),
                    child: KeyedSubtree(
                      key: _moreTabKey,
                      child: const Icon(CupertinoIcons.square_grid_2x2),
                    ),
                  ),
                  activeIcon: KeyedSubtree(
                    key: _moreActiveTabKey,
                    child: const Icon(CupertinoIcons.square_grid_2x2_fill),
                  ),
                  label: context.l10n.tabMore,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Semantics(
            button: true,
            label: _quickAddTooltip(context),
            child: GestureDetector(
              key: const ValueKey('satellite_quick_add'),
              onTap: () {
                LabHaptics.selection();
                _handleQuickAdd(context);
              },
              child: KeyedSubtree(
                key: _quickAddKey,
                child: LiquidGlass(
                  useShader: true,
                  blurSigma: 20,
                  borderRadius: BorderRadius.circular(24),
                  backgroundColor: isDark
                      ? const Color(0x38F59E0B)
                      : const Color(0x55FFFBF2),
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
          ),
        ],
      ),
    );
  }

  String _quickAddTooltip(BuildContext context) {
    final l10n = context.l10n;
    return switch (_currentIndex) {
      1 => l10n.newMaterial,
      2 => l10n.addReadyOil,
      _ => l10n.newFormula,
    };
  }

  void _openMoreTabsSheet(BuildContext context) {
    final anchorCtx =
        _moreTabKey.currentContext ??
        _moreActiveTabKey.currentContext ??
        context;
    final accent = AppColors.accent.resolveFrom(context);
    showGlassPopoverMenu(
      anchorContext: anchorCtx,
      width: 224,
      actions: [
        for (var i = 3; i < _tabs.length; i++)
          GlassPopoverAction(
            key: ValueKey('more_${_tabs[i].keyName}'),
            label: _labelForTab(context, i),
            icon: _currentIndex == i ? _tabs[i].activeIcon : _tabs[i].icon,
            iconColor: _currentIndex == i ? accent : null,
            isSelected: _currentIndex == i,
            onTap: () => _selectTabIndex(i),
          ),
      ],
    );
  }

  void _handleQuickAdd(BuildContext context) {
    switch (_currentIndex) {
      case 0:
        Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const CreateFormulaSheet()),
        );
        return;
      case 1:
        Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const CreateMaterialSheet()),
        );
        return;
      case 2:
        Navigator.push(
          context,
          CupertinoPageRoute(builder: (_) => const CreateOrEditReadyOilSheet()),
        );
        return;
      default:
        _openQuickCreatePopover(context);
    }
  }

  void _openQuickCreatePopover(BuildContext context) {
    final l10n = context.l10n;
    final anchorCtx = _quickAddKey.currentContext ?? context;
    final accent = AppColors.accent.resolveFrom(context);
    showGlassPopoverMenu(
      anchorContext: anchorCtx,
      width: 236,
      actions: [
        GlassPopoverAction(
          label: l10n.newFormula,
          icon: CupertinoIcons.lab_flask_solid,
          iconColor: accent,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const CreateFormulaSheet()),
          ),
        ),
        GlassPopoverAction(
          label: l10n.newMaterial,
          icon: CupertinoIcons.circle_grid_hex_fill,
          iconColor: accent,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(builder: (_) => const CreateMaterialSheet()),
          ),
        ),
        GlassPopoverAction(
          label: l10n.addReadyOil,
          icon: CupertinoIcons.drop_fill,
          iconColor: accent,
          onTap: () => Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (_) => const CreateOrEditReadyOilSheet(),
            ),
          ),
        ),
      ],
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
