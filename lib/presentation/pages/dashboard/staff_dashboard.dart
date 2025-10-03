import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/user.dart';
import '../../../core/theme/app_theme.dart';
import '../../widgets/navigation/adaptive_navigation.dart';
import '../../widgets/dashboard/responsive_dashboard_widgets.dart';

class StaffDashboard extends StatefulWidget {
  final User user;

  const StaffDashboard({super.key, required this.user});

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard> {
  int _selectedIndex = 0;

  final List<NavigationDestination> _destinations = [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveAppBar(
        title: 'WorkBuddy',
        user: widget.user,
        actions: [
          PopupMenuButton<String>(
            icon: CircleAvatar(
              backgroundColor: AppTheme.staffColor.withValues(alpha: 0.1),
              child: Text(
                widget.user.name.substring(0, 1).toUpperCase(),
                style: TextStyle(
                  color: AppTheme.staffColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  setState(() => _selectedIndex = 3);
                  break;
                case 'settings':
                  context.push('/settings');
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
          _buildHomeTab(),
          _buildTasksTab(),
          _buildAttendanceTab(),
          _buildProfileTab(),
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

  Widget _buildHomeTab() {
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
                  AppTheme.staffColor,
                  AppTheme.staffColor.withValues(alpha: 0.8),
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
                  'Good morning, ${widget.user.name.split(' ').first}!',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.user.designation ?? 'Team Member',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.access_time,
                            color: Colors.white,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Checked in at 9:15 AM',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Today's Overview
          ResponsiveSectionHeader(
            title: 'Today\'s Overview',
            subtitle: 'Your daily progress',
          ),
          
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.2,
            children: [
              ResponsiveStatsCard(
                title: 'Tasks Today',
                value: '6',
                icon: Icons.task_alt,
                color: AppTheme.primaryBlue,
                subtitle: '4 completed, 2 pending',
                onTap: () => setState(() => _selectedIndex = 1),
              ),
              ResponsiveStatsCard(
                title: 'Work Hours',
                value: '7.5h',
                icon: Icons.schedule,
                color: AppTheme.accentGreen,
                subtitle: 'Target: 8 hours',
                onTap: () => setState(() => _selectedIndex = 2),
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
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Quick Actions
          ResponsiveSectionHeader(
            title: 'Quick Actions',
            subtitle: 'Common tasks and actions',
          ),
          
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: [
              ResponsiveQuickActionButton(
                label: 'Check Out',
                icon: Icons.logout,
                color: AppTheme.accentRed,
                onPressed: () => _showCheckOutDialog(),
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
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Recent Activities
          ResponsiveSectionHeader(
            title: 'Recent Activities',
            action: TextButton(
              onPressed: () => context.push('/activities'),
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
                    'title': 'Task completed: API Integration',
                    'subtitle': 'Project: Mobile App Backend',
                    'time': '2h ago',
                    'icon': Icons.check_circle,
                    'color': AppTheme.accentGreen,
                  },
                  {
                    'title': 'Leave request submitted',
                    'subtitle': 'Vacation: Dec 24-26',
                    'time': '1 day ago',
                    'icon': Icons.calendar_today,
                    'color': AppTheme.accentOrange,
                  },
                  {
                    'title': 'Attended team meeting',
                    'subtitle': 'Sprint planning session',
                    'time': '2 days ago',
                    'icon': Icons.group,
                    'color': AppTheme.primaryBlue,
                  },
                  {
                    'title': 'Timesheet submitted',
                    'subtitle': 'Week ending Dec 15',
                    'time': '3 days ago',
                    'icon': Icons.access_time,
                    'color': AppTheme.neutralGray,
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

  Widget _buildTasksTab() {
    return const Center(
      child: Text('Tasks Management'),
    );
  }

  Widget _buildAttendanceTab() {
    return const Center(
      child: Text('Attendance Tracking'),
    );
  }

  Widget _buildProfileTab() {
    return const Center(
      child: Text('User Profile'),
    );
  }

  void _showCheckOutDialog() {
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
              // TODO: Implement check out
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
