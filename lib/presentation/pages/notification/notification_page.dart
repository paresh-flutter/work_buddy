import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../../core/utils/role_manager.dart';
import '../../../core/theme/app_theme.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
                title: const Text('Notifications'),
                backgroundColor: AppTheme.getRoleColor(currentUser.role),
                foregroundColor: Colors.white,
                bottom: TabBar(
                  controller: _tabController,
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'Tasks'),
                    Tab(text: 'Leaves'),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.mark_email_read),
                    onPressed: () => _markAllAsRead(),
                    tooltip: 'Mark all as read',
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () => context.push('/settings/notifications'),
                    tooltip: 'Notification settings',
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

    return TabBarView(
      controller: _tabController,
      children: [
        _buildNotificationList(_generateAllNotifications(appDataState, currentUser)),
        _buildNotificationList(_generateTaskNotifications(appDataState, currentUser)),
        _buildNotificationList(_generateLeaveNotifications(appDataState, currentUser)),
      ],
    );
  }

  Widget _buildNotificationList(List<NotificationItem> notifications) {
    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_none,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You\'re all caught up!',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AppDataBloc>().add(AppDataRefresh());
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return _buildNotificationCard(notification);
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationItem notification) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: notification.isRead ? 1 : 3,
      color: notification.isRead ? null : Colors.blue.shade50,
      child: InkWell(
        onTap: () => _handleNotificationTap(notification),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: notification.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  notification.icon,
                  color: notification.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              
              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: notification.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.message,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _formatTime(notification.timestamp),
                          style: TextStyle(
                            color: Colors.grey[500],
                            fontSize: 12,
                          ),
                        ),
                        const Spacer(),
                        if (notification.actionLabel != null)
                          TextButton(
                            onPressed: () => _handleNotificationAction(notification),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              minimumSize: Size.zero,
                            ),
                            child: Text(
                              notification.actionLabel!,
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<NotificationItem> _generateAllNotifications(AppDataLoaded appDataState, currentUser) {
    final notifications = <NotificationItem>[];
    
    notifications.addAll(_generateTaskNotifications(appDataState, currentUser));
    notifications.addAll(_generateLeaveNotifications(appDataState, currentUser));
    notifications.addAll(_generateAttendanceNotifications(appDataState, currentUser));
    notifications.addAll(_generateProjectNotifications(appDataState, currentUser));
    
    // Sort by timestamp (newest first)
    notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    
    return notifications;
  }

  List<NotificationItem> _generateTaskNotifications(AppDataLoaded appDataState, currentUser) {
    final notifications = <NotificationItem>[];
    final now = DateTime.now();
    
    // Overdue tasks
    final overdueTasks = appDataState.filteredTasks.where((task) =>
      task.assigneeId == currentUser.id &&
      task.dueDate != null &&
      task.dueDate!.isBefore(now) &&
      task.status != 'completed'
    ).toList();

    for (final task in overdueTasks) {
      final daysOverdue = now.difference(task.dueDate!).inDays;
      notifications.add(NotificationItem(
        id: 'overdue_${task.id}',
        title: 'Task Overdue',
        message: '${task.title} is $daysOverdue day${daysOverdue > 1 ? 's' : ''} overdue',
        timestamp: task.dueDate!,
        icon: Icons.warning,
        color: Colors.red,
        type: NotificationType.task,
        actionLabel: 'View Task',
        actionRoute: '/tasks/${task.id}',
        isRead: false,
      ));
    }

    // Tasks due today
    final tasksDueToday = appDataState.filteredTasks.where((task) =>
      task.assigneeId == currentUser.id &&
      task.dueDate != null &&
      task.dueDate!.year == now.year &&
      task.dueDate!.month == now.month &&
      task.dueDate!.day == now.day &&
      task.status != 'completed'
    ).toList();

    for (final task in tasksDueToday) {
      notifications.add(NotificationItem(
        id: 'due_today_${task.id}',
        title: 'Task Due Today',
        message: '${task.title} is due today',
        timestamp: task.dueDate!,
        icon: Icons.schedule,
        color: Colors.orange,
        type: NotificationType.task,
        actionLabel: 'View Task',
        actionRoute: '/tasks/${task.id}',
        isRead: false,
      ));
    }

    // New task assignments (if user can assign tasks)
    if (RoleManager.hasPermission(currentUser, Permission.assignTask)) {
      final recentTasks = appDataState.filteredTasks.where((task) =>
        task.createdById == currentUser.id &&
        task.createdAt.isAfter(now.subtract(const Duration(days: 7)))
      ).toList();

      for (final task in recentTasks) {
        final assignee = appDataState.employees.where((e) => e.id == task.assigneeId).firstOrNull;
        if (assignee != null) {
          notifications.add(NotificationItem(
            id: 'assigned_${task.id}',
            title: 'Task Assigned',
            message: 'You assigned "${task.title}" to ${assignee.name}',
            timestamp: task.createdAt,
            icon: Icons.assignment,
            color: Colors.blue,
            type: NotificationType.task,
            actionLabel: 'View Task',
            actionRoute: '/tasks/${task.id}',
            isRead: true,
          ));
        }
      }
    }

    return notifications;
  }

  List<NotificationItem> _generateLeaveNotifications(AppDataLoaded appDataState, currentUser) {
    final notifications = <NotificationItem>[];
    final now = DateTime.now();

    // Pending leave requests (for managers/admins)
    if (RoleManager.hasPermission(currentUser, Permission.approveLeave)) {
      final pendingLeaves = appDataState.filteredLeaves.where((leave) =>
        leave.status == 'pending'
      ).toList();

      for (final leave in pendingLeaves) {
        final employee = appDataState.employees.where((e) => e.id == leave.employeeId).firstOrNull;
        if (employee != null) {
          notifications.add(NotificationItem(
            id: 'pending_leave_${leave.id}',
            title: 'Leave Request Pending',
            message: '${employee.name} requested ${leave.type.toLowerCase()} from ${_formatDate(leave.startDate)}',
            timestamp: leave.createdAt ?? DateTime.now(),
            icon: Icons.pending_actions,
            color: Colors.orange,
            type: NotificationType.leave,
            actionLabel: 'Review',
            actionRoute: '/leaves/${leave.id}',
            isRead: false,
          ));
        }
      }
    }

    // Leave status updates for the user
    final myLeaves = appDataState.filteredLeaves.where((leave) =>
      leave.employeeId == currentUser.id &&
      leave.updatedAt != null &&
      leave.updatedAt!.isAfter(now.subtract(const Duration(days: 7)))
    ).toList();

    for (final leave in myLeaves) {
      if (leave.status == 'approved') {
        notifications.add(NotificationItem(
          id: 'approved_leave_${leave.id}',
          title: 'Leave Approved',
          message: 'Your ${leave.type.toLowerCase()} request has been approved',
          timestamp: leave.updatedAt!,
          icon: Icons.check_circle,
          color: Colors.green,
          type: NotificationType.leave,
          actionLabel: 'View Details',
          actionRoute: '/leaves/${leave.id}',
          isRead: false,
        ));
      } else if (leave.status == 'rejected') {
        notifications.add(NotificationItem(
          id: 'rejected_leave_${leave.id}',
          title: 'Leave Rejected',
          message: 'Your ${leave.type.toLowerCase()} request has been rejected',
          timestamp: leave.updatedAt!,
          icon: Icons.cancel,
          color: Colors.red,
          type: NotificationType.leave,
          actionLabel: 'View Details',
          actionRoute: '/leaves/${leave.id}',
          isRead: false,
        ));
      }
    }

    return notifications;
  }

  List<NotificationItem> _generateAttendanceNotifications(AppDataLoaded appDataState, currentUser) {
    final notifications = <NotificationItem>[];
    final now = DateTime.now();

    // Check if user forgot to check out yesterday
    final yesterday = now.subtract(const Duration(days: 1));
    final yesterdayAttendance = appDataState.filteredAttendance.where((attendance) =>
      attendance.employeeId == currentUser.id &&
      attendance.date.year == yesterday.year &&
      attendance.date.month == yesterday.month &&
      attendance.date.day == yesterday.day
    ).firstOrNull;

    if (yesterdayAttendance?.checkInTime != null && yesterdayAttendance?.checkOutTime == null) {
      notifications.add(NotificationItem(
        id: 'forgot_checkout_${yesterdayAttendance!.id}',
        title: 'Forgot to Check Out',
        message: 'You forgot to check out yesterday. Please update your attendance.',
        timestamp: yesterday,
        icon: Icons.logout,
        color: Colors.orange,
        type: NotificationType.attendance,
        actionLabel: 'Update',
        actionRoute: '/attendance/history',
        isRead: false,
      ));
    }

    return notifications;
  }

  List<NotificationItem> _generateProjectNotifications(AppDataLoaded appDataState, currentUser) {
    final notifications = <NotificationItem>[];
    final now = DateTime.now();

    // Project deadlines approaching
    final myProjects = appDataState.filteredProjects.where((project) =>
      project.teamMembers.contains(currentUser.id) || project.managerId == currentUser.id
    ).toList();

    for (final project in myProjects) {
      if (project.endDate != null) {
        final daysUntilDeadline = project.endDate!.difference(now).inDays;
        
        if (daysUntilDeadline <= 7 && daysUntilDeadline >= 0 && project.status == 'active') {
          notifications.add(NotificationItem(
            id: 'project_deadline_${project.id}',
            title: 'Project Deadline Approaching',
            message: '${project.name} is due in $daysUntilDeadline day${daysUntilDeadline != 1 ? 's' : ''}',
            timestamp: project.endDate!.subtract(Duration(days: 7 - daysUntilDeadline)),
            icon: Icons.schedule,
            color: daysUntilDeadline <= 3 ? Colors.red : Colors.orange,
            type: NotificationType.project,
            actionLabel: 'View Project',
            actionRoute: '/projects/${project.id}',
            isRead: false,
          ));
        }
      }
    }

    return notifications;
  }

  void _handleNotificationTap(NotificationItem notification) {
    // Mark as read
    setState(() {
      notification.isRead = true;
    });

    // Navigate to the relevant page
    if (notification.actionRoute != null) {
      context.push(notification.actionRoute!);
    }
  }

  void _handleNotificationAction(NotificationItem notification) {
    if (notification.actionRoute != null) {
      context.push(notification.actionRoute!);
    }
  }

  void _markAllAsRead() {
    setState(() {
      // In a real app, this would update the backend
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All notifications marked as read'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class NotificationItem {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final NotificationType type;
  final String? actionLabel;
  final String? actionRoute;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    required this.icon,
    required this.color,
    required this.type,
    this.actionLabel,
    this.actionRoute,
    this.isRead = false,
  });
}

enum NotificationType {
  task,
  leave,
  attendance,
  project,
  general,
}
