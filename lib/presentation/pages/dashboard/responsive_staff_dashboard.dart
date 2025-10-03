import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/navigation/navigation_wrapper.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class ResponsiveStaffDashboard extends StatelessWidget {
  final User user;

  const ResponsiveStaffDashboard({super.key, required this.user});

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
        title: const Text('WorkBuddy'),
      ),
      body: ResponsiveDashboardLayout(
        welcomeCard: ResponsiveWelcomeCard(
          greeting: 'Good morning, ${user.name.split(' ').first}!',
          role: user.designation ?? 'Team Member',
          subtitle: 'Have a productive day!',
          color: AppTheme.staffColor,
          additionalInfo: _buildStaffInfo(),
        ),
        statsCards: _buildStatsCards(context),
        quickActions: _buildQuickActions(context),
        activitiesSection: _buildActivitiesSection(context),
      ),
    );
  }

  Widget _buildStaffInfo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.access_time,
            color: Colors.white,
            size: 16,
          ),
          const SizedBox(width: 4),
          Text(
            'Checked in at 9:15 AM',
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStatsCards(BuildContext context) {
    return [
      ResponsiveStatsCard(
        title: 'Tasks Today',
        value: '6',
        icon: Icons.task_alt,
        color: AppTheme.primaryBlue,
        subtitle: '4 completed, 2 pending',
        onTap: () => context.push('/tasks'),
      ),
      ResponsiveStatsCard(
        title: 'Work Hours',
        value: '7.5h',
        icon: Icons.schedule,
        color: AppTheme.accentGreen,
        subtitle: 'Target: 8 hours',
        onTap: () => context.push('/attendance'),
      ),
      ResponsiveStatsCard(
        title: 'Leave Balance',
        value: '12',
        icon: Icons.beach_access,
        color: AppTheme.accentOrange,
        subtitle: 'Days remaining',
        onTap: () => context.push('/leaves'),
      ),
      ResponsiveStatsCard(
        title: 'This Week',
        value: '85%',
        icon: Icons.trending_up,
        color: AppTheme.accentGreen,
        subtitle: 'Productivity score',
      ),
      ResponsiveStatsCard(
        title: 'Projects',
        value: '3',
        icon: Icons.folder,
        color: AppTheme.primaryBlue,
        subtitle: 'Active assignments',
      ),
      ResponsiveStatsCard(
        title: 'Performance',
        value: '4.6',
        icon: Icons.star,
        color: AppTheme.accentGreen,
        subtitle: 'Monthly rating',
      ),
    ];
  }

  List<Widget> _buildQuickActions(BuildContext context) {
    return [
      ResponsiveQuickActionButton(
        label: 'Check Out',
        icon: Icons.logout,
        color: AppTheme.accentRed,
        onPressed: () => _showCheckOutDialog(context),
      ),
      ResponsiveQuickActionButton(
        label: 'Apply Leave',
        icon: Icons.calendar_today,
        color: AppTheme.accentOrange,
        onPressed: () => context.push('/leaves/apply'),
      ),
      ResponsiveQuickActionButton(
        label: 'View Payslip',
        icon: Icons.receipt,
        color: AppTheme.accentGreen,
        onPressed: () => context.push('/payslips'),
      ),
      ResponsiveQuickActionButton(
        label: 'Submit Report',
        icon: Icons.description,
        color: AppTheme.primaryBlue,
        onPressed: () => context.push('/reports/submit'),
      ),
      ResponsiveQuickActionButton(
        label: 'Team Chat',
        icon: Icons.chat,
        color: AppTheme.managerColor,
        onPressed: () => context.push('/chat'),
      ),
      ResponsiveQuickActionButton(
        label: 'Help & Support',
        icon: Icons.help_outline,
        color: AppTheme.neutralGray,
        onPressed: () => context.push('/support'),
      ),
    ];
  }

  Widget _buildActivitiesSection(BuildContext context) {
    final activities = [
      ActivityItem(
        title: 'Task completed: API Integration',
        subtitle: 'Project: Mobile App Backend',
        time: '2h ago',
        icon: Icons.check_circle,
        color: AppTheme.accentGreen,
      ),
      ActivityItem(
        title: 'Leave request submitted',
        subtitle: 'Vacation: Dec 24-26',
        time: '1 day ago',
        icon: Icons.calendar_today,
        color: AppTheme.accentOrange,
      ),
      ActivityItem(
        title: 'Attended team meeting',
        subtitle: 'Sprint planning session',
        time: '2 days ago',
        icon: Icons.group,
        color: AppTheme.primaryBlue,
      ),
      ActivityItem(
        title: 'Timesheet submitted',
        subtitle: 'Week ending Dec 15',
        time: '3 days ago',
        icon: Icons.access_time,
        color: AppTheme.neutralGray,
      ),
      ActivityItem(
        title: 'Training completed',
        subtitle: 'Flutter Advanced Concepts',
        time: '1 week ago',
        icon: Icons.school,
        color: AppTheme.staffColor,
      ),
    ];

    return Column(
      children: [
        ResponsiveSectionHeader(
          title: 'Recent Activities',
          action: TextButton(
            onPressed: () => context.push('/activities'),
            child: const Text('View All'),
          ),
        ),
        ResponsiveActivityList(activities: activities),
      ],
    );
  }


  void _showCheckOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Check Out'),
        content: const Text('Are you sure you want to check out for today?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Checked out successfully')),
              );
            },
            child: const Text('Check Out'),
          ),
        ],
      ),
    );
  }
}
