import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/navigation/adaptive_navigation.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class AdminDashboard extends StatefulWidget {
  final User user;

  const AdminDashboard({super.key, required this.user});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;

  final List<NavigationDestination> _destinations = [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveAppBar(
        title: 'Admin Dashboard',
        user: widget.user,
        actions: [
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: AppTheme.adminColor.withValues(alpha: 0.1),
              child: Text(
                widget.user.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: AppTheme.adminColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  context.push('/profile');
                  break;
                case 'logout':
                  // TODO: Implement logout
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
                value: 'logout',
                child: ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Logout'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildDashboardTab(),
          _buildEmployeesTab(),
          _buildAnalyticsTab(),
          _buildSettingsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: _destinations,
      ),
    );
  }

  Widget _buildDashboardTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.adminColor,
                  AppTheme.adminColor.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, ${widget.user.name.split(' ').first}!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'System Administrator',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.admin_panel_settings,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Full system access',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Stats Overview
          ResponsiveSectionHeader(
            title: 'System Overview',
            subtitle: 'Key metrics and statistics',
          ),
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.2,
            children: [
              ResponsiveStatsCard(
                title: 'Total Employees',
                value: '156',
                icon: Icons.people,
                color: AppTheme.primaryBlue,
                subtitle: '+12 this month',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              ResponsiveStatsCard(
                title: 'Active Projects',
                value: '24',
                icon: Icons.work,
                color: AppTheme.accentGreen,
                subtitle: '8 completed',
                onTap: () => context.push('/projects'),
              ),
              ResponsiveStatsCard(
                title: 'Pending Leaves',
                value: '8',
                icon: Icons.pending_actions,
                color: AppTheme.accentOrange,
                subtitle: 'Requires approval',
                onTap: () => context.push('/leaves'),
              ),
              ResponsiveStatsCard(
                title: 'System Health',
                value: '98%',
                icon: Icons.health_and_safety,
                color: AppTheme.accentGreen,
                subtitle: 'All systems operational',
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Quick Actions
          ResponsiveSectionHeader(
            title: 'Quick Actions',
            subtitle: 'Frequently used admin functions',
          ),
          
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: [
              ResponsiveQuickActionButton(
                label: 'Add Employee',
                icon: Icons.person_add,
                color: AppTheme.primaryBlue,
                onPressed: () => context.push('/employees/add'),
              ),
              ResponsiveQuickActionButton(
                label: 'System Reports',
                icon: Icons.assessment,
                color: AppTheme.accentGreen,
                onPressed: () => context.push('/reports'),
              ),
              ResponsiveQuickActionButton(
                label: 'User Management',
                icon: Icons.manage_accounts,
                color: AppTheme.adminColor,
                onPressed: () => context.push('/users'),
              ),
              ResponsiveQuickActionButton(
                label: 'Backup Data',
                icon: Icons.backup,
                color: AppTheme.accentOrange,
                onPressed: () => _showBackupDialog(),
              ),
              ResponsiveQuickActionButton(
                label: 'System Logs',
                icon: Icons.list_alt,
                color: AppTheme.neutralGray,
                onPressed: () => context.push('/logs'),
              ),
              ResponsiveQuickActionButton(
                label: 'Settings',
                icon: Icons.settings,
                color: AppTheme.darkGray,
                onPressed: () => setState(() => _selectedIndex = 3),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Recent Activities
          ResponsiveSectionHeader(
            title: 'Recent System Activities',
            action: TextButton(
              onPressed: () => context.push('/activities'),
              child: const Text('View All'),
            ),
          ),
          
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 5,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                    child: Icon(
                      Icons.person,
                      color: AppTheme.primaryBlue,
                      size: 20,
                    ),
                  ),
                  title: Text('New employee registered'),
                  subtitle: Text('John Doe joined as Software Developer'),
                  trailing: Text(
                    '2h ago',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeesTab() {
    return const Center(
      child: Text('Employees Management'),
    );
  }

  Widget _buildAnalyticsTab() {
    return const Center(
      child: Text('Analytics Dashboard'),
    );
  }

  Widget _buildSettingsTab() {
    return const Center(
      child: Text('System Settings'),
    );
  }

  void _showBackupDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('System Backup'),
        content: const Text('Do you want to create a system backup?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement backup
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Backup initiated')),
              );
            },
            child: const Text('Backup'),
          ),
        ],
      ),
    );
  }
}
