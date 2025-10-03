import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/navigation/adaptive_navigation.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class ManagerDashboard extends StatefulWidget {
  final User user;

  const ManagerDashboard({super.key, required this.user});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  int _selectedIndex = 0;

  final List<NavigationDestination> _destinations = [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveAppBar(
        title: 'Manager Dashboard',
        user: widget.user,
        actions: [
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: AppTheme.managerColor.withValues(alpha: 0.1),
              child: Text(
                widget.user.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: AppTheme.managerColor,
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
          _buildTeamTab(),
          _buildProjectsTab(),
          _buildApprovalsTab(),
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
                  AppTheme.managerColor,
                  AppTheme.managerColor.withValues(alpha: 0.8),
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
                  'Hello, ${widget.user.name.split(' ').first}!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Team Manager',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.supervisor_account,
                      color: Colors.white.withValues(alpha: 0.9),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Leading 12 team members',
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
          
          // Team Performance Overview
          ResponsiveSectionHeader(
            title: 'Team Performance',
            subtitle: 'Your team\'s key metrics',
          ),
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.2,
            children: [
              ResponsiveStatsCard(
                title: 'Team Members',
                value: '12',
                icon: Icons.group,
                color: AppTheme.managerColor,
                subtitle: '2 on leave today',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              ResponsiveStatsCard(
                title: 'Active Tasks',
                value: '28',
                icon: Icons.task_alt,
                color: AppTheme.primaryBlue,
                subtitle: '85% completion rate',
                onTap: () => setState(() => _selectedIndex = 2),
              ),
              ResponsiveStatsCard(
                title: 'Pending Approvals',
                value: '5',
                icon: Icons.pending_actions,
                color: AppTheme.accentOrange,
                subtitle: 'Requires your attention',
                onTap: () => setState(() => _selectedIndex = 3),
              ),
              ResponsiveStatsCard(
                title: 'Team Productivity',
                value: '92%',
                icon: Icons.trending_up,
                color: AppTheme.accentGreen,
                subtitle: '+5% from last week',
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Quick Actions
          ResponsiveSectionHeader(
            title: 'Quick Actions',
            subtitle: 'Manage your team efficiently',
          ),
          
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: [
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
                onPressed: () => _scheduleMeeting(),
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
                onPressed: () => setState(() => _selectedIndex = 3),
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
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Team Activities
          ResponsiveSectionHeader(
            title: 'Recent Team Activities',
            action: TextButton(
              onPressed: () => context.push('/activities/team'),
              child: const Text('View All'),
            ),
          ),
          
          Card(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 4,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final activities = [
                  {
                    'title': 'Sarah completed Mobile App UI',
                    'subtitle': 'Project: WorkBuddy Mobile',
                    'time': '30m ago',
                    'icon': Icons.check_circle,
                    'color': AppTheme.accentGreen,
                  },
                  {
                    'title': 'Mike requested leave approval',
                    'subtitle': 'Vacation: Dec 20-25',
                    'time': '1h ago',
                    'icon': Icons.pending,
                    'color': AppTheme.accentOrange,
                  },
                  {
                    'title': 'Team standup meeting',
                    'subtitle': 'Daily sync completed',
                    'time': '2h ago',
                    'icon': Icons.group,
                    'color': AppTheme.managerColor,
                  },
                  {
                    'title': 'New task assigned to Alex',
                    'subtitle': 'Backend API development',
                    'time': '3h ago',
                    'icon': Icons.assignment,
                    'color': AppTheme.primaryBlue,
                  },
                ];
                
                final activity = activities[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (activity['color'] as Color).withValues(alpha: 0.1),
                    child: Icon(
                      activity['icon'] as IconData,
                      color: activity['color'] as Color,
                      size: 20,
                    ),
                  ),
                  title: Text(activity['title'] as String),
                  subtitle: Text(activity['subtitle'] as String),
                  trailing: Text(
                    activity['time'] as String,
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

  Widget _buildTeamTab() {
    return const Center(
      child: Text('Team Management'),
    );
  }

  Widget _buildProjectsTab() {
    return const Center(
      child: Text('Project Management'),
    );
  }

  Widget _buildApprovalsTab() {
    return const Center(
      child: Text('Pending Approvals'),
    );
  }

  void _scheduleMeeting() {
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
              // TODO: Implement meeting scheduling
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
