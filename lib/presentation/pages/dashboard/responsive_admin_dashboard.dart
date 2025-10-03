import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/navigation/navigation_wrapper.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class ResponsiveAdminDashboard extends StatelessWidget {
  final User user;

  const ResponsiveAdminDashboard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).matchedLocation;
    
    return NavigationWrapper(
      user: user,
      currentRoute: currentRoute,
      child: _buildDashboardContent(context),
    );
  }

  Widget _buildDashboardContent(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
      ),
      body: ResponsiveDashboardLayout(
        welcomeCard: ResponsiveWelcomeCard(
          greeting: 'Welcome back, ${user.name.split(' ').first}!',
          role: 'System Administrator',
          subtitle: 'Full system access',
          color: AppTheme.adminColor,
          additionalInfo: _buildAdminInfo(),
        ),
        statsCards: _buildStatsCards(context),
        quickActions: _buildQuickActions(context),
        activitiesSection: _buildActivitiesSection(context),
      ),
    );
  }

  Widget _buildAdminInfo() {
    return Row(
      children: [
        Icon(
          Icons.admin_panel_settings,
          color: Colors.white.withValues(alpha: 0.9),
          size: 20,
        ),
        const SizedBox(width: 8),
        const Text(
          'Full system access',
          style: TextStyle(
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildStatsCards(BuildContext context) {
    return [
      ResponsiveStatsCard(
        title: 'Total Employees',
        value: '156',
        icon: Icons.people,
        color: AppTheme.primaryBlue,
        subtitle: '+12 this month',
        onTap: () => context.push('/employees'),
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
      ResponsiveStatsCard(
        title: 'Monthly Revenue',
        value: '₹2.4M',
        icon: Icons.trending_up,
        color: AppTheme.primaryBlue,
        subtitle: '+15% from last month',
      ),
      ResponsiveStatsCard(
        title: 'Server Uptime',
        value: '99.9%',
        icon: Icons.dns,
        color: AppTheme.accentGreen,
        subtitle: 'Last 30 days',
      ),
    ];
  }

  List<Widget> _buildQuickActions(BuildContext context) {
    return [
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
        onPressed: () => _showBackupDialog(context),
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
        onPressed: () => context.push('/settings'),
      ),
    ];
  }

  Widget _buildActivitiesSection(BuildContext context) {
    final activities = [
      ActivityItem(
        title: 'New employee registered',
        subtitle: 'John Doe joined as Software Developer',
        time: '2h ago',
        icon: Icons.person_add,
        color: AppTheme.primaryBlue,
      ),
      ActivityItem(
        title: 'System backup completed',
        subtitle: 'Daily backup finished successfully',
        time: '4h ago',
        icon: Icons.backup,
        color: AppTheme.accentGreen,
      ),
      ActivityItem(
        title: 'Security alert resolved',
        subtitle: 'Suspicious login attempt blocked',
        time: '6h ago',
        icon: Icons.security,
        color: AppTheme.accentOrange,
      ),
      ActivityItem(
        title: 'Performance report generated',
        subtitle: 'Monthly analytics ready for review',
        time: '8h ago',
        icon: Icons.analytics,
        color: AppTheme.adminColor,
      ),
      ActivityItem(
        title: 'Database optimization',
        subtitle: 'Query performance improved by 25%',
        time: '1d ago',
        icon: Icons.speed,
        color: AppTheme.accentGreen,
      ),
    ];

    return Column(
      children: [
        ResponsiveSectionHeader(
          title: 'Recent System Activities',
          action: TextButton(
            onPressed: () => context.push('/activities'),
            child: const Text('View All'),
          ),
        ),
        ResponsiveActivityList(activities: activities),
      ],
    );
  }

  void _showBackupDialog(BuildContext context) {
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
