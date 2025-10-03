import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/utils/responsive_utils.dart';
import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/user.dart';

class NavigationWrapper extends StatelessWidget {
  final Widget child;
  final User user;
  final String currentRoute;

  const NavigationWrapper({
    super.key,
    required this.child,
    required this.user,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    final navigationType = ResponsiveUtils.getNavigationType(context);

    switch (navigationType) {
      case NavigationType.rail:
        return _buildNavigationRail(context);
      case NavigationType.drawer:
        return _buildDrawerNavigation(context);
      case NavigationType.bottom:
        return _buildBottomNavigation(context);
    }
  }

  Widget _buildNavigationRail(BuildContext context) {
    final destinations = _getNavigationDestinations();
    final selectedIndex = _getSelectedIndex();

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (index) => _navigateToIndex(context, index),
            labelType: NavigationRailLabelType.all,
            backgroundColor: Theme.of(context).colorScheme.surface,
            leading: _buildUserAvatar(context, isRail: true),
            destinations: destinations
                .map((dest) => NavigationRailDestination(
                      icon: dest.icon,
                      selectedIcon: dest.selectedIcon,
                      label: Text(dest.label),
                    ))
                .toList(),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildDrawerNavigation(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WorkBuddy'),
        actions: [
          _buildUserAvatar(context),
          const SizedBox(width: 16),
        ],
      ),
      drawer: _buildNavigationDrawer(context),
      body: child,
    );
  }

  Widget _buildBottomNavigation(BuildContext context) {
    final destinations = _getNavigationDestinations();
    final selectedIndex = _getSelectedIndex();

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) => _navigateToIndex(context, index),
        destinations: destinations,
      ),
    );
  }

  Widget _buildNavigationDrawer(BuildContext context) {
    final destinations = _getNavigationDestinations();
    final selectedIndex = _getSelectedIndex();

    return NavigationDrawer(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        _navigateToIndex(context, index);
        Navigator.pop(context); // Close drawer
      },
      children: [
        _buildDrawerHeader(context),
        const SizedBox(height: 16),
        ...destinations.map((dest) {
          return NavigationDrawerDestination(
            icon: dest.icon,
            selectedIcon: dest.selectedIcon,
            label: Text(dest.label),
          );
        }),
        const Divider(),
        _buildDrawerFooter(context),
      ],
    );
  }

  Widget _buildDrawerHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.getRoleColor(user.role),
            AppTheme.getRoleColor(user.role).withValues(alpha: 0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              user.name.substring(0, 1).toUpperCase(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            user.role.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerFooter(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              context.go('/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
              context.go('/support');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              // Handle logout
              context.go('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUserAvatar(BuildContext context, {bool isRail = false}) {
    return Container(
      margin: EdgeInsets.all(isRail ? 8 : 0),
      child: PopupMenuButton<String>(
        child: CircleAvatar(
          backgroundColor: AppTheme.getRoleColor(user.role).withValues(alpha: 0.1),
          child: Text(
            user.name.substring(0, 1).toUpperCase(),
            style: TextStyle(
              color: AppTheme.getRoleColor(user.role),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        onSelected: (value) {
          switch (value) {
            case 'profile':
              context.go('/profile');
              break;
            case 'settings':
              context.go('/settings');
              break;
            case 'logout':
              context.go('/login');
              break;
          }
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'profile',
            child: ListTile(
              leading: Icon(Icons.person_outline),
              title: Text('Profile'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuItem(
            value: 'settings',
            child: ListTile(
              leading: Icon(Icons.settings_outlined),
              title: Text('Settings'),
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const PopupMenuItem(
            value: 'logout',
            child: ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text('Logout', style: TextStyle(color: Colors.red)),
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  List<NavigationDestination> _getNavigationDestinations() {
    // Return role-specific navigation destinations
    switch (user.role.toLowerCase()) {
      case 'admin':
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Employees',
          ),
          const NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ];
      case 'manager':
        return [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          const NavigationDestination(
            icon: Icon(Icons.group_outlined),
            selectedIcon: Icon(Icons.group),
            label: 'Team',
          ),
          const NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Projects',
          ),
          const NavigationDestination(
            icon: Icon(Icons.approval),
            selectedIcon: Icon(Icons.approval),
            label: 'Approvals',
          ),
        ];
      case 'staff':
      default:
        return [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          const NavigationDestination(
            icon: Icon(Icons.task_outlined),
            selectedIcon: Icon(Icons.task),
            label: 'Tasks',
          ),
          const NavigationDestination(
            icon: Icon(Icons.access_time_outlined),
            selectedIcon: Icon(Icons.access_time),
            label: 'Attendance',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ];
    }
  }

  int _getSelectedIndex() {
    // Determine selected index based on current route
    if (currentRoute.startsWith('/dashboard')) return 0;
    if (currentRoute.startsWith('/employees') || currentRoute.startsWith('/team')) return 1;
    if (currentRoute.startsWith('/analytics') || currentRoute.startsWith('/projects')) return 2;
    if (currentRoute.startsWith('/settings') || currentRoute.startsWith('/approvals')) return 3;
    if (currentRoute.startsWith('/tasks')) return 1;
    if (currentRoute.startsWith('/attendance')) return 2;
    if (currentRoute.startsWith('/profile')) return 3;
    return 0; // Default to first tab
  }

  void _navigateToIndex(BuildContext context, int index) {
    // Navigate based on role and index
    switch (user.role.toLowerCase()) {
      case 'admin':
        switch (index) {
          case 0:
            context.go('/dashboard');
            break;
          case 1:
            context.go('/employees');
            break;
          case 2:
            context.go('/analytics');
            break;
          case 3:
            context.go('/settings');
            break;
        }
        break;
      case 'manager':
        switch (index) {
          case 0:
            context.go('/dashboard');
            break;
          case 1:
            context.go('/employees'); // Team management
            break;
          case 2:
            context.go('/projects');
            break;
          case 3:
            context.go('/leaves/approvals');
            break;
        }
        break;
      case 'staff':
      default:
        switch (index) {
          case 0:
            context.go('/dashboard');
            break;
          case 1:
            context.go('/tasks');
            break;
          case 2:
            context.go('/attendance');
            break;
          case 3:
            context.go('/profile');
            break;
        }
        break;
    }
  }
}
