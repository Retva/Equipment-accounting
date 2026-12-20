import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';

import '../data/auth_store.dart';
import '../data/role_access.dart';
import '../screens/analytics/analytics_screen.dart';
import '../screens/equipment/equipment_form_screen.dart';
import '../screens/equipment/equipment_screen.dart';
import '../screens/operations/operations_screen.dart';
import '../screens/overview/overview_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../theme/app_colors.dart';
import 'app_navigation.dart';

class _ShellTab {
  const _ShellTab({
    required this.pageIndex,
    required this.page,
    required this.destination,
  });

  final int pageIndex;
  final Widget page;
  final NavigationDestination destination;
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  static const _allPages = <Widget>[
    OverviewScreen(),
    EquipmentScreen(),
    OperationsScreen(),
    AnalyticsScreen(),
    ProfileScreen(),
  ];

  List<_ShellTab> _tabsFor(RoleAccess access) {
    return [
      if (access.canViewHome)
        const _ShellTab(
          pageIndex: 0,
          page: OverviewScreen(),
          destination: NavigationDestination(
            icon: Icon(PhosphorIconsRegular.house),
            selectedIcon: Icon(PhosphorIconsBold.house, color: AppColors.neon),
            label: 'Главная',
          ),
        ),
      if (access.canViewEquipment)
        const _ShellTab(
          pageIndex: 1,
          page: EquipmentScreen(),
          destination: NavigationDestination(
            icon: Icon(PhosphorIconsRegular.package),
            selectedIcon:
                Icon(PhosphorIconsBold.package, color: AppColors.neon),
            label: 'Техника',
          ),
        ),
      if (access.canViewOperations)
        const _ShellTab(
          pageIndex: 2,
          page: OperationsScreen(),
          destination: NavigationDestination(
            icon: Icon(PhosphorIconsRegular.arrowsClockwise),
            selectedIcon: Icon(
              PhosphorIconsBold.arrowsClockwise,
              color: AppColors.neon,
            ),
            label: 'Операции',
          ),
        ),
      if (access.canViewReports)
        const _ShellTab(
          pageIndex: 3,
          page: AnalyticsScreen(),
          destination: NavigationDestination(
            icon: Icon(PhosphorIconsRegular.chartPieSlice),
            selectedIcon: Icon(
              PhosphorIconsBold.chartPieSlice,
              color: AppColors.neon,
            ),
            label: 'Отчёты',
          ),
        ),
      const _ShellTab(
        pageIndex: 4,
        page: ProfileScreen(),
        destination: NavigationDestination(
          icon: Icon(PhosphorIconsRegular.userCircle),
          selectedIcon: Icon(
            PhosphorIconsBold.userCircle,
            color: AppColors.neon,
          ),
          label: 'Профиль',
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<AppNavigation>();
    final access = context.watch<AuthStore>().access;
    final tabs = _tabsFor(access);

    final selectedTab = tabs.indexWhere((t) => t.pageIndex == nav.index);
    final safeSelected = selectedTab >= 0 ? selectedTab : 0;
    if (selectedTab < 0 && tabs.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AppNavigation>().goTo(tabs.first.pageIndex);
      });
    }

    return Scaffold(
      body: IndexedStack(
        index: nav.index.clamp(0, _allPages.length - 1),
        children: _allPages,
      ),
      floatingActionButton: nav.index == 1 && access.canManageEquipment
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const EquipmentFormScreen(),
                  ),
                );
              },
              icon: const Icon(PhosphorIconsBold.plus),
              label: const Text('Добавить'),
            )
          : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.navBar,
          border: Border(top: BorderSide(color: AppColors.cardBorder)),
        ),
        child: SafeArea(
          top: false,
          child: NavigationBar(
            height: 68,
            backgroundColor: AppColors.navBar,
            indicatorColor: AppColors.neonSoft,
            selectedIndex: safeSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (i) => nav.goTo(tabs[i].pageIndex),
            destinations: tabs.map((t) => t.destination).toList(),
          ),
        ),
      ),
    );
  }
}
