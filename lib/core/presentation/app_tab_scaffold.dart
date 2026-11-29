import 'dart:ui';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:perfumery_lab/core/l10n/l10n_ext.dart';
import 'package:perfumery_lab/core/theme/app_colors.dart';
import 'package:perfumery_lab/core/utils/haptics.dart';
import 'package:perfumery_lab/features/formulas/presentation/formulas_list_screen.dart';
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
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    return CupertinoPageScaffold(
      resizeToAvoidBottomInset: false,
      child: Stack(
        children: [
          // Screen content with IndexedStack for preserving state
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: _screens,
            ),
          ),

          // Anchored Analytical Lab Tab Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildBottomBar(context, isDark, bottomPadding),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(
    BuildContext context,
    bool isDark,
    double bottomPadding,
  ) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.only(
            left: 4,
            right: 4,
            top: 6,
            bottom: bottomPadding > 0 ? bottomPadding : 8,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xEB0F141A)
                : const Color(0xEBFFFFFF),
            border: Border(
              top: BorderSide(
                color: AppColors.separator.resolveFrom(context),
                width: 0.75,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_tabs.length, (index) {
              final tab = _tabs[index];
              final label = _labelForTab(context, index);
              final isSelected = _currentIndex == index;
              return Expanded(
                child: CupertinoButton(
                  key: ValueKey('tab_${tab.keyName}'),
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  minimumSize: const Size(44, 44),
                  onPressed: () {
                    if (_currentIndex != index) {
                      LabHaptics.selection();
                      setState(() => _currentIndex = index);
                    }
                  },
                  child: _buildTabButton(context, tab, label, isSelected, isDark),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton(
    BuildContext context,
    _TabItemData tab,
    String label,
    bool isSelected,
    bool isDark,
  ) {
    final activeColor = AppColors.accent.resolveFrom(context);
    final inactiveColor = AppColors.tertiaryLabel.resolveFrom(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSelected ? tab.activeIcon : tab.icon,
            size: 20,
            color: isSelected ? activeColor : inactiveColor,
          ),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? activeColor : inactiveColor,
              ),
            ),
          ),
        ],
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
