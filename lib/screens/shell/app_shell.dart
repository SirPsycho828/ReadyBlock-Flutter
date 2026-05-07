import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/neighborhood_provider.dart';
import '../../providers/household_provider.dart';
import '../../providers/welfare_provider.dart';
import '../../providers/emergency_provider.dart';
import '../../providers/locale_provider.dart';
import 'bottom_tab_bar.dart';
import 'top_nav_bar.dart';

// Resident tabs
import '../resident/dashboard_screen.dart';
import '../resident/map_screen.dart';
import '../resident/profile_screen.dart';
import '../resident/plans_screen.dart';
import '../resident/settings_screen.dart';

// Coordinator tabs
import '../coordinator/dashboard_screen.dart' as coord;
import '../coordinator/members_screen.dart';

// Admin tabs
import '../admin/overview_screen.dart';
import '../admin/neighborhoods_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _initProviders();
  }

  void _initProviders() {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    if (user.neighborhoodId != null) {
      context.read<NeighborhoodProvider>().loadNeighborhood(user.neighborhoodId!);
      context.read<HouseholdProvider>().loadHousehold(
        user.uid,
        neighborhoodId: user.neighborhoodId,
      );
      context.read<WelfareProvider>().load(user.neighborhoodId!);
      context.read<EmergencyProvider>().load(user.neighborhoodId!);
      context.read<HouseholdProvider>().loadNeighborhoodHouseholds(user.neighborhoodId!);
    }
    if (user.isAdmin) {
      context.read<NeighborhoodProvider>().loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    if (user == null) return const SizedBox.shrink();

    if (user.isAdmin) return _buildAdmin(user);
    if (user.isCoordinator) return _buildCoordinator(user);
    return _buildResident(user);
  }

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  Widget _buildResident(AppUser user) {
    final locale = context.watch<LocaleProvider>();
    final screens = [
      ResidentDashboardScreen(onSwitchTab: _goToTab),
      const MapScreen(),
      const ProfileScreen(),
      const PlansScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomTabBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          BottomTabItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: locale.t('nav.home')),
          BottomTabItem(icon: Icons.map_outlined, selectedIcon: Icons.map_rounded, label: locale.t('nav.map')),
          BottomTabItem(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: locale.t('nav.profile')),
          BottomTabItem(icon: Icons.description_outlined, selectedIcon: Icons.description_rounded, label: locale.t('nav.plans')),
          BottomTabItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: locale.t('nav.settings')),
        ],
      ),
    );
  }

  Widget _buildCoordinator(AppUser user) {
    final locale = context.watch<LocaleProvider>();
    final screens = [
      ResidentDashboardScreen(onSwitchTab: _goToTab),
      const MapScreen(),
      const coord.CoordinatorDashboardScreen(),
      const MembersScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: screens),
      bottomNavigationBar: BottomTabBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: [
          BottomTabItem(icon: Icons.home_outlined, selectedIcon: Icons.home_rounded, label: locale.t('nav.home')),
          BottomTabItem(icon: Icons.map_outlined, selectedIcon: Icons.map_rounded, label: locale.t('nav.map')),
          BottomTabItem(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded, label: locale.t('nav.dashboard')),
          BottomTabItem(icon: Icons.people_outline_rounded, selectedIcon: Icons.people_rounded, label: locale.t('nav.members')),
          BottomTabItem(icon: Icons.settings_outlined, selectedIcon: Icons.settings_rounded, label: locale.t('nav.settings')),
        ],
      ),
    );
  }

  Widget _buildAdmin(AppUser user) {
    final locale = context.watch<LocaleProvider>();
    final screens = [
      const AdminOverviewScreen(),
      const AdminNeighborhoodsScreen(),
    ];

    return Scaffold(
      appBar: TopNavBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        labels: [locale.t('admin.overview'), locale.t('admin.neighborhoods')],
        onSignOut: () => context.read<AuthProvider>().signOut(),
      ),
      body: IndexedStack(
        index: _currentIndex.clamp(0, screens.length - 1),
        children: screens,
      ),
    );
  }
}
