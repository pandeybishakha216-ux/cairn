import 'package:flutter/material.dart';

import '../../core/widgets/mountain_scene.dart';
import '../../services/auth_service.dart';
import 'dashboard_screen.dart';

/// The main layout after logging in: bottom navigation with 5 tabs.
/// Teammates replace each placeholder tab with their real screen.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        onStartHike: () => _goTo(2),
        onExploreTrails: () => _goTo(1),
      ),
      // TODO(trails): replace with the Explore / trail list screen.
      const _ComingSoonTab(title: 'Explore trails', icon: Icons.explore),
      // TODO(maps): replace with the Record hike screen.
      const _ComingSoonTab(
          title: 'Record a hike', icon: Icons.radio_button_checked),
      // TODO(social): replace with the Community / groups screen.
      const _ComingSoonTab(title: 'Community', icon: Icons.groups),
      // TODO(profile): replace with the Profile screen.
      const _ProfileTab(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _goTo,
        backgroundColor: Colors.white,
        indicatorColor: CairnColors.moss.withValues(alpha: 0.15),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: CairnColors.moss),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore, color: CairnColors.moss),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.radio_button_checked),
            selectedIcon:
            Icon(Icons.radio_button_checked, color: CairnColors.sunset),
            label: 'Record',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups, color: CairnColors.moss),
            label: 'Community',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person, color: CairnColors.moss),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ComingSoonTab extends StatelessWidget {
  const _ComingSoonTab({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.sand,
      appBar: AppBar(
        title: Text(title),
        backgroundColor: CairnColors.sand,
        foregroundColor: CairnColors.forest,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 64, color: CairnColors.moss.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            const Text(
              'Coming soon',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: CairnColors.forest,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'A teammate is building this screen.',
              style: TextStyle(color: CairnColors.ink.withValues(alpha: 0.6)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CairnColors.sand,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: CairnColors.sand,
        foregroundColor: CairnColors.forest,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.person,
                size: 64, color: CairnColors.moss.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            const Text(
              'Profile coming soon',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: CairnColors.forest,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => AuthService().signOut(),
              style: FilledButton.styleFrom(
                backgroundColor: CairnColors.forest,
              ),
              icon: const Icon(Icons.logout),
              label: const Text('Log out'),
            ),
          ],
        ),
      ),
    );
  }
}