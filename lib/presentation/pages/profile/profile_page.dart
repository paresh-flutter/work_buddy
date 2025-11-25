import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/role_manager.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        if (authState is! AuthAuthenticated) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final currentUser = authState.user;

        return BlocBuilder<AppDataBloc, AppDataState>(
          builder: (context, appDataState) {
            return Scaffold(
              appBar: AppBar(
                title: const Text('Profile', style: TextStyle(color: Colors.white),),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                actionsIconTheme: IconThemeData(color: Colors.white),
                iconTheme: IconThemeData(color: Colors.white),
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.getRoleColor(currentUser.role),
                        AppTheme.getRoleColor(currentUser.role).withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => context.push('/profile/edit'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () => context.push('/settings'),
                  ),
                ],
              ),
              body: _buildBody(appDataState, currentUser),
            );
          },
        );
      },
    );
  }

  Widget _buildBody(AppDataState appDataState, currentUser) {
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

    if (appDataState is! AppDataLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    // Get user's statistics
    final myTasks = appDataState.tasks.where((t) => t.assigneeId == currentUser.id).toList();
    final myAttendance = appDataState.attendance.where((a) => a.employeeId == currentUser.id).toList();
    final myLeaves = appDataState.leaves.where((l) => l.employeeId == currentUser.id).toList();

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AppDataBloc>().add(AppDataRefresh());
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            _buildProfileHeader(currentUser),
            SizedBox(height: 24.h),

            // Quick Stats
            _buildQuickStats(myTasks, myAttendance, myLeaves),
            SizedBox(height: 24.h),

            // Personal Information
            _buildPersonalInfo(currentUser),
            SizedBox(height: 24.h),

            // Work Information
            _buildWorkInfo(currentUser),
            SizedBox(height: 24.h),

            // Recent Activity
            _buildRecentActivity(myTasks, myAttendance),
            SizedBox(height: 24.h),

            // Quick Actions
            _buildQuickActions(currentUser),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader(currentUser) {
    return Card(
      elevation: 4,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              AppTheme.getRoleColor(currentUser.role),
              AppTheme.getRoleColor(currentUser.role).withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Row(
            children: [
              // Profile Picture
              CircleAvatar(
                radius: 40.r,
                backgroundColor: Colors.white.withOpacity(0.2),
                backgroundImage: currentUser.profileImageUrl != null
                    ? NetworkImage(currentUser.profileImageUrl!)
                    : null,
                child: currentUser.profileImageUrl == null
                    ? Text(
                        currentUser.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    : null,
              ),
              SizedBox(width: 20.w),
              
              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      currentUser.name,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      currentUser.designation,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Text(
                        currentUser.role.toUpperCase(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Edit Button
              IconButton(
                onPressed: () => context.push('/profile/edit'),
                icon: const Icon(Icons.edit, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickStats(List myTasks, List myAttendance, List myLeaves) {
    final completedTasks = myTasks.where((t) => t.status == 'completed').length;
    final activeTasks = myTasks.where((t) => t.status != 'completed').length;
    final thisMonthAttendance = myAttendance.where((a) {
      final now = DateTime.now();
      return a.date.year == now.year && a.date.month == now.month;
    }).length;
    final pendingLeaves = myLeaves.where((l) => l.status == 'pending').length;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Stats',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Active Tasks',
                    '$activeTasks',
                    Icons.task_alt,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    'Completed',
                    '$completedTasks',
                    Icons.check_circle,
                    Colors.green,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'This Month',
                    '$thisMonthAttendance days',
                    Icons.calendar_today,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatItem(
                    'Pending Leaves',
                    '$pendingLeaves',
                    Icons.pending,
                    Colors.purple,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28.sp),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.sp,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPersonalInfo(currentUser) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Personal Information',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => context.push('/profile/edit'),
                  icon: Icon(Icons.edit, size: 16.sp),
                  label: const Text('Edit'),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildInfoRow('Email', currentUser.email, Icons.email),
            _buildInfoRow('Phone', currentUser.phone.toString(), Icons.phone),
            // if (currentUser.address != null)
            //   _buildInfoRow('Address', currentUser.address!, Icons.location_on),
            // if (currentUser.emergencyContact != null)
            //   _buildInfoRow('Emergency Contact', currentUser.emergencyContact!, Icons.contact_emergency),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkInfo(currentUser) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Work Information',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            _buildInfoRow('Department', currentUser.department, Icons.business),
            _buildInfoRow('Designation', currentUser.designation, Icons.work),
            _buildInfoRow('Role', currentUser.role.toUpperCase(), Icons.admin_panel_settings),
            // if (currentUser.joiningDate != null)
            //   _buildInfoRow(
            //     'Joining Date',
            //     '${currentUser.joiningDate!.day}/${currentUser.joiningDate!.month}/${currentUser.joiningDate!.year}',
            //     Icons.calendar_today,
            //   ),
            // if (currentUser.salary != null)
            //   _buildInfoRow('Salary', '\$${currentUser.salary!.toStringAsFixed(0)}', Icons.attach_money),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Row(
        children: [
          Icon(icon, size: 20.sp, color: Colors.grey[600]),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentActivity(List myTasks, List myAttendance) {
    final recentTasks = myTasks
        .where((t) => t.updatedAt.isAfter(DateTime.now().subtract(const Duration(days: 7))))
        .take(3)
        .toList();

    final recentAttendance = myAttendance
        .where((a) => a.date.isAfter(DateTime.now().subtract(const Duration(days: 7))))
        .take(3)
        .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  'Recent Activity',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.push('/activity'),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            if (recentTasks.isNotEmpty) ...[
              const Text(
                'Recent Tasks',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              ...recentTasks.map((task) => _buildActivityItem(
                task.title,
                'Task ${task.status}',
                _getTaskStatusIcon(task.status),
                _getTaskStatusColor(task.status),
                task.updatedAt,
              )),
              const SizedBox(height: 16),
            ],
            
            if (recentAttendance.isNotEmpty) ...[
              const Text(
                'Recent Attendance',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              ...recentAttendance.map((attendance) => _buildActivityItem(
                'Attendance',
                '${attendance.workingHours.toStringAsFixed(1)} hours worked',
                Icons.access_time,
                Colors.blue,
                attendance.date,
              )),
            ],
            
            if (recentTasks.isEmpty && recentAttendance.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No recent activity',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(String title, String subtitle, IconData icon, Color color, DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Text(
            _formatDate(date),
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(currentUser) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.5,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
              children: [
                _buildActionButton(
                  'Edit Profile',
                  Icons.edit,
                  Colors.blue,
                  () => context.push('/profile/edit'),
                ),
                _buildActionButton(
                  'Settings',
                  Icons.settings,
                  Colors.grey,
                  () => context.push('/settings'),
                ),
                _buildActionButton(
                  'My Tasks',
                  Icons.task_alt,
                  Colors.green,
                  () => context.push('/tasks?filter=my'),
                ),
                _buildActionButton(
                  'Attendance',
                  Icons.access_time,
                  Colors.orange,
                  () => context.push('/attendance'),
                ),
                if (RoleManager.hasPermission(currentUser, Permission.viewAllEmployees))
                  _buildActionButton(
                    'Team',
                    Icons.group,
                    Colors.purple,
                    () => context.push('/employees'),
                  ),
                _buildActionButton(
                  'Help & Support',
                  Icons.help,
                  Colors.teal,
                  () => context.push('/help'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(String label, IconData icon, Color color, VoidCallback onPressed) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getTaskStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Icons.check_circle;
      case 'in_progress':
        return Icons.play_circle;
      case 'review':
        return Icons.rate_review;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  Color _getTaskStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'in_progress':
        return Colors.blue;
      case 'review':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;
    
    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '$difference days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
