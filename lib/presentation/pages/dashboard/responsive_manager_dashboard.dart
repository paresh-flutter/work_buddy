import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/navigation/navigation_wrapper.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class ResponsiveManagerDashboard extends StatelessWidget {
  final User user;

  const ResponsiveManagerDashboard({super.key, required this.user});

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
        title: const Text('Manager Dashboard'),
      ),
      body: ResponsiveDashboardLayout(
        welcomeCard: ResponsiveWelcomeCard(
          greeting: 'Hello, ${user.name.split(' ').first}!',
          role: 'Team Manager',
          subtitle: 'Leading your team to success',
          color: AppTheme.managerColor,
          additionalInfo: _buildManagerInfo(),
        ),
        statsCards: _buildStatsCards(context),
        quickActions: _buildQuickActions(context),
        activitiesSection: _buildActivitiesSection(context),
      ),
    );
  }

  Widget _buildManagerInfo() {
    return Row(
      children: [
        Icon(
          Icons.supervisor_account,
          color: Colors.white.withValues(alpha: 0.9),
          size: 20,
        ),
        const SizedBox(width: 8),
        Text(
          'Leading 12 team members',
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildStatsCards(BuildContext context) {
    return [
      ResponsiveStatsCard(
        title: 'Team Members',
        value: '12',
        icon: Icons.group,
        color: AppTheme.managerColor,
        subtitle: '2 on leave today',
        onTap: () => context.push('/employees'),
      ),
      ResponsiveStatsCard(
        title: 'Active Tasks',
        value: '28',
        icon: Icons.task_alt,
        color: AppTheme.primaryBlue,
        subtitle: '85% completion rate',
        onTap: () => context.push('/projects'),
      ),
      ResponsiveStatsCard(
        title: 'Pending Approvals',
        value: '5',
        icon: Icons.pending_actions,
        color: AppTheme.accentOrange,
        subtitle: 'Requires your attention',
        onTap: () => context.push('/leaves/approvals'),
      ),
      ResponsiveStatsCard(
        title: 'Team Productivity',
        value: '92%',
        icon: Icons.trending_up,
        color: AppTheme.accentGreen,
        subtitle: '+5% from last week',
      ),
      ResponsiveStatsCard(
        title: 'Projects',
        value: '8',
        icon: Icons.folder,
        color: AppTheme.primaryBlue,
        subtitle: '3 due this week',
      ),
      ResponsiveStatsCard(
        title: 'Team Score',
        value: '4.8',
        icon: Icons.star,
        color: AppTheme.accentGreen,
        subtitle: 'Performance rating',
      ),
    ];
  }

  List<Widget> _buildQuickActions(BuildContext context) {
    return [
      ResponsiveQuickActionButton(
        label: 'Assign Task',
        icon: Icons.assignment,
        color: AppTheme.primaryBlue,
        onPressed: () => context.push('/tasks/assign'),
      ),
      ResponsiveQuickActionButton(
        label: 'Team Meeting',
        icon: Icons.video_call,
        color: AppTheme.managerColor,
        onPressed: () => _scheduleMeeting(context),
      ),
      ResponsiveQuickActionButton(
        label: 'Performance Review',
        icon: Icons.assessment,
        color: AppTheme.accentGreen,
        onPressed: () => context.push('/reviews'),
      ),
      ResponsiveQuickActionButton(
        label: 'Approve Leaves',
        icon: Icons.approval,
        color: AppTheme.accentOrange,
        onPressed: () => context.push('/leaves/approvals'),
      ),
      ResponsiveQuickActionButton(
        label: 'Team Report',
        icon: Icons.analytics,
        color: AppTheme.neutralGray,
        onPressed: () => context.push('/reports/team'),
      ),
      ResponsiveQuickActionButton(
        label: 'Time Tracking',
        icon: Icons.access_time,
        color: AppTheme.darkGray,
        onPressed: () => context.push('/timesheet'),
      ),
    ];
  }

  Widget _buildActivitiesSection(BuildContext context) {
    final activities = [
      ActivityItem(
        title: 'Sarah completed Mobile App UI',
        subtitle: 'Project: WorkBuddy Mobile',
        time: '30m ago',
        icon: Icons.check_circle,
        color: AppTheme.accentGreen,
      ),
      ActivityItem(
        title: 'Mike requested leave approval',
        subtitle: 'Vacation: Dec 20-25',
        time: '1h ago',
        icon: Icons.pending,
        color: AppTheme.accentOrange,
      ),
      ActivityItem(
        title: 'Team standup meeting',
        subtitle: 'Daily sync completed',
        time: '2h ago',
        icon: Icons.group,
        color: AppTheme.managerColor,
      ),
      ActivityItem(
        title: 'New task assigned to Alex',
        subtitle: 'Backend API development',
        time: '3h ago',
        icon: Icons.assignment,
        color: AppTheme.primaryBlue,
      ),
      ActivityItem(
        title: 'Sprint planning completed',
        subtitle: 'Next iteration goals set',
        time: '1d ago',
        icon: Icons.event,
        color: AppTheme.managerColor,
      ),
    ];

    return Column(
      children: [
        ResponsiveSectionHeader(
          title: 'Recent Team Activities',
          action: TextButton(
            onPressed: () => context.push('/activities/team'),
            child: const Text('View All'),
          ),
        ),
        ResponsiveActivityList(activities: activities),
      ],
    );
  }


  void _scheduleMeeting(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Schedule Team Meeting'),
        content: const Text('Would you like to schedule a team meeting?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Meeting scheduled')),
              );
            },
            child: const Text('Schedule'),
          ),
        ],
      ),
    );
  }
}
