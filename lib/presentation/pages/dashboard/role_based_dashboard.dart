import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/auth/auth_event.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/role_manager.dart';

class RoleBasedDashboard extends StatefulWidget {
  const RoleBasedDashboard({super.key});

  @override
  State<RoleBasedDashboard> createState() => _RoleBasedDashboardState();
}

class _RoleBasedDashboardState extends State<RoleBasedDashboard> {
  int _selectedIndex = 0;
  bool _isAppDataInitialized = false;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is! AuthAuthenticated) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final user = state.user;

        // Initialize AppDataBloc when user is authenticated
        if (!_isAppDataInitialized) {
          context.read<AppDataBloc>().add(AppDataInitialize(user));
          _isAppDataInitialized = true;
        }

        return BlocBuilder<AppDataBloc, AppDataState>(
          builder: (context, appDataState) {
            return Scaffold(
              appBar: AppBar(
                title: Text('Welcome, ${user.name.split(' ').first}!', style: TextStyle(color: Colors.white),),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                actionsIconTheme: IconThemeData(color: Colors.white),
                iconTheme: IconThemeData(color: Colors.white),
                flexibleSpace: Container(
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
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () {
                      // TODO: Navigate to notifications
                    },
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'profile':
                          context.push('/profile');
                          break;
                        case 'settings':
                          context.push('/settings');
                          break;
                        case 'logout':
                          _showLogoutDialog(context);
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
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'logout',
                        child: ListTile(
                          leading: Icon(Icons.logout, color: Colors.red),
                          title: Text('Logout', style: TextStyle(color: Colors.red)),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: CircleAvatar(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: Text(
                          user.name.substring(0, 1).toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              body: SafeArea(child: _buildBody(user, appDataState)),
              bottomNavigationBar: _buildBottomNavigationBar(user),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(user, AppDataState appDataState) {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardHome(user, appDataState);
      case 1:
        return _buildTasksView(user, appDataState);
      case 2:
        return _buildAttendanceView(user, appDataState);
      case 3:
        return _buildMoreView(user, appDataState);
      default:
        return _buildDashboardHome(user, appDataState);
    }
  }

  Widget _buildDashboardHome(user, AppDataState appDataState) {
    if (appDataState is AppDataLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (appDataState is AppDataError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: ${appDataState.message}'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.read<AppDataBloc>().add(AppDataRefresh()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final data = appDataState is AppDataLoaded ? appDataState : null;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Role-based greeting
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.getRoleColor(user.role),
                  AppTheme.getRoleColor(user.role).withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getRoleBasedGreeting(user),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${user.department ?? 'WorkBuddy'} • ${user.designation ?? user.role}',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Quick Stats with real data
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.2,
            children: _buildStatsCards(user, data),
          ),

          const SizedBox(height: 24),

          // Quick Actions - Role-based
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: _buildRoleBasedQuickActions(user),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildStatsCards(user, AppDataLoaded? data) {
    if (data == null) {
      // Show loading placeholders
      return List.generate(4, (index) =>
        _buildStatsCard('Loading...', '--', Icons.hourglass_empty, Colors.grey)
      );
    }

    switch (user.role.toLowerCase()) {
      case 'admin':
        return [
          _buildStatsCard(
            'Employees',
            '${data.filteredEmployees.length}',
            Icons.people,
            AppTheme.primaryBlue
          ),
          _buildStatsCard(
            'Projects',
            '${data.filteredProjects.length}',
            Icons.work,
            AppTheme.accentGreen
          ),
          _buildStatsCard(
            'Pending Leaves',
            '${data.filteredLeaves.where((l) => l.status == 'pending').length}',
            Icons.pending,
            AppTheme.accentOrange
          ),
          _buildStatsCard(
            'Active Tasks',
            '${data.filteredTasks.where((t) => t.status != 'completed').length}',
            Icons.task_alt,
            AppTheme.accentGreen
          ),
        ];
      case 'manager':
        final teamSize = data.filteredEmployees.length;
        final pendingApprovals = data.filteredLeaves.where((l) => l.status == 'pending').length;
        final activeTasks = data.filteredTasks.where((t) => t.status != 'completed').length;
        final completedTasks = data.filteredTasks.where((t) => t.status == 'completed').length;
        final totalTasks = data.filteredTasks.length;
        final progress = totalTasks > 0 ? ((completedTasks / totalTasks) * 100).round() : 0;

        return [
          _buildStatsCard('Team', '$teamSize', Icons.group, AppTheme.managerColor),
          _buildStatsCard('Active Tasks', '$activeTasks', Icons.task_alt, AppTheme.primaryBlue),
          _buildStatsCard('Approvals', '$pendingApprovals', Icons.approval, AppTheme.accentOrange),
          _buildStatsCard('Progress', '$progress%', Icons.trending_up, AppTheme.accentGreen),
        ];
      case 'staff':
      default:
        final myTasks = data.filteredTasks.length;
        final completedTasks = data.filteredTasks.where((t) => t.status == 'completed').length;
        final myLeaves = data.filteredLeaves.length;
        final todayAttendance = data.filteredAttendance.where((a) =>
          a.date.year == DateTime.now().year &&
          a.date.month == DateTime.now().month &&
          a.date.day == DateTime.now().day
        ).firstOrNull;
        final hoursToday = todayAttendance?.workingHours ?? 0.0;

        return [
          _buildStatsCard('My Tasks', '$myTasks', Icons.task_alt, AppTheme.primaryBlue),
          _buildStatsCard('Completed', '$completedTasks', Icons.check_circle, AppTheme.accentGreen),
          _buildStatsCard('Leave Balance', '$myLeaves', Icons.beach_access, AppTheme.accentOrange),
          _buildStatsCard('Today', '${hoursToday.toStringAsFixed(1)}h', Icons.schedule, AppTheme.accentGreen),
        ];
    }
  }

  Widget _buildStatsCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildRoleBasedQuickActions(user) {
    List<Widget> actions = [];

    // Common actions for all users
    if (RoleManager.hasPermission(user, Permission.createTask)) {
      actions.add(_buildQuickAction('New Task', Icons.add_task, () => context.push('/tasks/create')));
    }

    if (RoleManager.hasPermission(user, Permission.applyLeave)) {
      actions.add(_buildQuickAction('Apply Leave', Icons.calendar_today, () => context.push('/leaves/apply')));
    }

    if (RoleManager.hasPermission(user, Permission.markAttendance)) {
      actions.add(_buildQuickAction('Attendance', Icons.access_time, () => context.push('/attendance')));
    }

    // Manager/Admin specific actions
    if (RoleManager.hasPermission(user, Permission.assignTask)) {
      actions.add(_buildQuickAction('Assign Task', Icons.assignment, () => context.push('/tasks/assign')));
    }

    if (RoleManager.hasPermission(user, Permission.approveLeave)) {
      actions.add(_buildQuickAction('Approvals', Icons.check_circle, () => context.push('/leaves/approvals')));
    }

    if (RoleManager.hasPermission(user, Permission.viewTeamAnalytics)) {
      actions.add(_buildQuickAction('Analytics', Icons.analytics, () => context.push('/analytics')));
    }

    if (RoleManager.hasPermission(user, Permission.createProject)) {
      actions.add(_buildQuickAction('New Project', Icons.work, () => context.push('/projects/create')));
    }

    // Admin-only actions
    if (RoleManager.hasPermission(user, Permission.createEmployee)) {
      actions.add(_buildQuickAction('Add User', Icons.person_add, () => context.push('/employees/create')));
    }

    if (RoleManager.hasPermission(user, Permission.systemSettings)) {
      actions.add(_buildQuickAction('Settings', Icons.settings, () => context.push('/settings/system')));
    }

    if (RoleManager.hasPermission(user, Permission.viewLogs)) {
      actions.add(_buildQuickAction('System Logs', Icons.list_alt, () => context.push('/logs')));
    }

    // Staff-specific actions
    if (!RoleManager.hasPermission(user, Permission.viewAllEmployees)) {
      actions.add(_buildQuickAction('My Profile', Icons.person, () => context.push('/profile')));
      actions.add(_buildQuickAction('Chat', Icons.chat, () => context.push('/chat')));
      actions.add(_buildQuickAction('Support', Icons.help, () => context.push('/support')));
    }

    // Limit to 6 actions for better UI
    return actions.take(6).toList();
  }

  Widget _buildDataVisibilityInfo(user, AppDataLoaded data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.visibility, color: AppTheme.getRoleColor(user.role)),
                const SizedBox(width: 8),
                Text(
                  'Your Data Access (${user.role.toUpperCase()})',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDataAccessItem('Tasks', data.filteredTasks.length, Icons.task_alt),
                _buildDataAccessItem('Projects', data.filteredProjects.length, Icons.work),
                _buildDataAccessItem('Employees', data.filteredEmployees.length, Icons.people),
                _buildDataAccessItem('Leaves', data.filteredLeaves.length, Icons.calendar_today),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _getDataAccessDescription(user),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDataAccessItem(String label, int count, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10),
        ),
      ],
    );
  }

  String _getDataAccessDescription(user) {
    switch (user.role.toLowerCase()) {
      case 'admin':
        return 'You can see all data across the system';
      case 'manager':
        return 'You can see your team data, projects you manage, and your own data';
      case 'staff':
      default:
        return 'You can see data assigned to you and data you created';
    }
  }

  Widget _buildQuickAction(String label, IconData icon, VoidCallback onPressed) {
    return Card(
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTasksView(user, AppDataState appDataState) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.task_alt, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Tasks',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Task management features'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/tasks'),
            child: const Text('Go to Tasks'),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceView(user, AppDataState appDataState) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.access_time, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Attendance',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Attendance tracking features'),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.push('/attendance'),
            child: const Text('Go to Attendance'),
          ),
        ],
      ),
    );
  }

  Widget _buildMoreView(user, AppDataState appDataState) {
    List<Widget> sections = [];

    // Management section - Role-based
    List<Widget> managementItems = [];
    if (RoleManager.hasPermission(user, Permission.viewAllEmployees)) {
      managementItems.add(_buildMenuItem(Icons.people, 'Employees', () => context.push('/employees')));
    }
    if (RoleManager.hasPermission(user, Permission.viewProjects)) {
      managementItems.add(_buildMenuItem(Icons.folder, 'Projects', () => context.push('/projects')));
    }
    if (RoleManager.hasPermission(user, Permission.viewLeaves)) {
      managementItems.add(_buildMenuItem(Icons.calendar_today, 'Leave Management', () => context.push('/leaves')));
    }
    if (RoleManager.hasPermission(user, Permission.assignTask)) {
      managementItems.add(_buildMenuItem(Icons.assignment, 'Task Assignment', () => context.push('/tasks/assign')));
    }

    if (managementItems.isNotEmpty) {
      sections.add(_buildMenuSection('Management', managementItems));
      sections.add(const SizedBox(height: 24));
    }

    // Analytics & Reports section - Role-based
    List<Widget> analyticsItems = [];
    if (RoleManager.hasPermission(user, Permission.viewAnalytics)) {
      analyticsItems.add(_buildMenuItem(Icons.analytics, 'System Analytics', () => context.push('/analytics')));
    }
    if (RoleManager.hasPermission(user, Permission.viewTeamAnalytics)) {
      analyticsItems.add(_buildMenuItem(Icons.bar_chart, 'Team Reports', () => context.push('/reports/team')));
    }
    if (RoleManager.hasPermission(user, Permission.viewAttendance)) {
      analyticsItems.add(_buildMenuItem(Icons.history, 'Attendance History', () => context.push('/attendance/history')));
    }
    if (RoleManager.hasPermission(user, Permission.generateReports)) {
      analyticsItems.add(_buildMenuItem(Icons.description, 'Generate Reports', () => context.push('/reports')));
    }

    if (analyticsItems.isNotEmpty) {
      sections.add(_buildMenuSection('Analytics & Reports', analyticsItems));
      sections.add(const SizedBox(height: 24));
    }

    // System Administration - Admin only
    List<Widget> adminItems = [];
    if (RoleManager.hasPermission(user, Permission.manageUsers)) {
      adminItems.add(_buildMenuItem(Icons.manage_accounts, 'User Management', () => context.push('/users')));
    }
    if (RoleManager.hasPermission(user, Permission.systemSettings)) {
      adminItems.add(_buildMenuItem(Icons.admin_panel_settings, 'System Settings', () => context.push('/settings/system')));
    }
    if (RoleManager.hasPermission(user, Permission.viewLogs)) {
      adminItems.add(_buildMenuItem(Icons.list_alt, 'System Logs', () => context.push('/logs')));
    }
    if (RoleManager.hasPermission(user, Permission.backupData)) {
      adminItems.add(_buildMenuItem(Icons.backup, 'Backup & Restore', () => context.push('/backup')));
    }

    if (adminItems.isNotEmpty) {
      sections.add(_buildMenuSection('System Administration', adminItems));
      sections.add(const SizedBox(height: 24));
    }

    // Communication section - All users
    sections.add(_buildMenuSection('Communication', [
      _buildMenuItem(Icons.chat, 'Chat', () => context.push('/chat')),
      _buildMenuItem(Icons.notifications, 'Notifications', () {}),
      if (RoleManager.hasPermission(user, Permission.createChannels))
        _buildMenuItem(Icons.group_add, 'Create Channel', () {}),
    ]));
    sections.add(const SizedBox(height: 24));

    // Account section - All users
    sections.add(_buildMenuSection('Account', [
      _buildMenuItem(Icons.person, 'Profile', () => context.push('/profile')),
      _buildMenuItem(Icons.settings, 'Settings', () => context.push('/settings')),
      if (!RoleManager.hasPermission(user, Permission.viewAllEmployees))
        _buildMenuItem(Icons.help, 'Support', () => context.push('/support')),
    ]));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: sections,
    );
  }

  Widget _buildMenuSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 12),
        ...items,
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  BottomNavigationBar _buildBottomNavigationBar(user) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: _selectedIndex,
      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.task_alt),
          label: 'Tasks',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.access_time),
          label: 'Attendance',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.more_horiz),
          label: 'More',
        ),
      ],
    );
  }

  String _getRoleBasedGreeting(user) {
    final hour = DateTime.now().hour;
    String timeGreeting;

    if (hour < 12) {
      timeGreeting = 'Good Morning';
    } else if (hour < 17) {
      timeGreeting = 'Good Afternoon';
    } else {
      timeGreeting = 'Good Evening';
    }

    switch (user.role.toLowerCase()) {
      case 'admin':
        return '$timeGreeting, Admin ${user.name.split(' ').first}!';
      case 'manager':
        return '$timeGreeting, Manager ${user.name.split(' ').first}!';
      default:
        return '$timeGreeting, ${user.name.split(' ').first}!';
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              // Show loading indicator
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Row(
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 16),
                      Text('Logging out...'),
                    ],
                  ),
                  duration: Duration(seconds: 2),
                ),
              );
              // Trigger logout
              context.read<AuthBloc>().add(AuthLogoutRequested());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}
