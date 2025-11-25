import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../../domain/entities/task.dart';
import '../../../core/utils/role_manager.dart';
import '../../../core/theme/app_theme.dart';

class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'All';
  String _selectedSort = 'Due Date';

  final List<String> _filters = ['All', 'My Tasks', 'Assigned by Me', 'Overdue', 'Completed'];
  final List<String> _sortOptions = ['Due Date', 'Priority', 'Created Date', 'Title'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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
                title: const Text('Tasks', style: TextStyle(color: Colors.white),),
                actionsIconTheme: IconThemeData(color: Colors.white),
                iconTheme: IconThemeData(color: Colors.white),
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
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
                bottom: TabBar(
                  controller: _tabController,
                  tabAlignment: TabAlignment.center,
                  labelStyle: TextStyle(color: Colors.white),
                  unselectedLabelColor: Colors.white,
                  unselectedLabelStyle: TextStyle(color: Colors.white),
                  indicatorColor: Colors.white,
                  indicatorPadding: EdgeInsets.zero,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: const [
                    Tab(text: 'All'),
                    Tab(text: 'To Do'),
                    Tab(text: 'In Progress'),
                    Tab(text: 'Completed'),
                  ],
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.view_kanban),
                    onPressed: () => context.push('/tasks/kanban'),
                  ),
                  // if (RoleManager.hasPermission(currentUser, Permission.createTask))
                  //   IconButton(
                  //     icon: const Icon(Icons.add),
                  //     onPressed: () => context.push('/tasks/create'),
                  //   ),
                ],
              ),
              body: Column(
                children: [
                  // Filters and Sort
                  Container(
                    padding: EdgeInsets.all(16.w),
                    child: Row(
                      children: [
                        Flexible(
                          child: _buildFilterDropdown(),
                        ),
                        SizedBox(width: 16.w),
                        Flexible(
                          child: _buildSortDropdown(),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildTaskList('all', appDataState, currentUser),
                        _buildTaskList('todo', appDataState, currentUser),
                        _buildTaskList('in_progress', appDataState, currentUser),
                        _buildTaskList('completed', appDataState, currentUser),
                      ],
                    ),
                  ),
                ],
              ),
              floatingActionButton: RoleManager.hasPermission(currentUser, Permission.createTask)
                  ? FloatingActionButton(
                      onPressed: () => context.push('/tasks/create'),
                      backgroundColor: AppTheme.getRoleColor(currentUser.role),
                      child: const Icon(Icons.add, color: Colors.white),
                    )
                  : null,
            );
          },
        );
      },
    );
  }

  Widget _buildFilterDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: _selectedFilter,
      decoration: const InputDecoration(
        labelText: 'Filter',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: _filters.map((filter) {
        return DropdownMenuItem(
          value: filter,
          child: Text(filter),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedFilter = value!;
        });
      },
    );
  }

  Widget _buildSortDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: _selectedSort,
      decoration: const InputDecoration(
        labelText: 'Sort by',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: _sortOptions.map((sort) {
        return DropdownMenuItem(
          value: sort,
          child: Text(sort),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedSort = value!;
        });
      },
    );
  }

  Widget _buildTaskList(String status, AppDataState appDataState, currentUser) {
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

    List<Task> tasks = appDataState.filteredTasks;

    // Apply role-based filtering first
    tasks = tasks.where((task) =>
      RoleManager.canViewTask(currentUser, task)
    ).toList();

    // Apply status filter
    if (status != 'all') {
      tasks = tasks.where((task) => task.status == status).toList();
    }

    // Apply additional filters
    tasks = _applyFilters(tasks, currentUser);

    // Apply sorting
    tasks = _applySorting(tasks);

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.task_alt,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No tasks found',
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              RoleManager.hasPermission(currentUser, Permission.createTask)
                  ? 'Create a new task to get started'
                  : 'No tasks assigned to you yet',
              style: TextStyle(
                color: Colors.grey[500],
              ),
            ),
            if (RoleManager.hasPermission(currentUser, Permission.createTask)) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => context.push('/tasks/create'),
                icon: const Icon(Icons.add),
                label: const Text('Create Task'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.getRoleColor(currentUser.role),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<AppDataBloc>().add(AppDataRefresh());
      },
      child: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _buildTaskCard(task, appDataState, currentUser);
        },
      ),
    );
  }

  List<Task> _applyFilters(List<Task> tasks, currentUser) {
    switch (_selectedFilter) {
      case 'My Tasks':
        return tasks.where((task) => task.assigneeId == currentUser.id).toList();
      case 'Assigned by Me':
        return tasks.where((task) => task.createdById == currentUser.id).toList();
      case 'Overdue':
        final now = DateTime.now();
        return tasks.where((task) =>
          task.dueDate != null &&
          task.dueDate!.isBefore(now) &&
          task.status != 'completed'
        ).toList();
      case 'Completed':
        return tasks.where((task) => task.status == 'completed').toList();
      default:
        return tasks;
    }
  }

  List<Task> _applySorting(List<Task> tasks) {
    switch (_selectedSort) {
      case 'Due Date':
        tasks.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case 'Priority':
        final priorityOrder = {'high': 0, 'medium': 1, 'low': 2};
        tasks.sort((a, b) {
          final aOrder = priorityOrder[a.priority] ?? 3;
          final bOrder = priorityOrder[b.priority] ?? 3;
          return aOrder.compareTo(bOrder);
        });
        break;
      case 'Created Date':
        tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'Title':
        tasks.sort((a, b) => a.title.compareTo(b.title));
        break;
    }
    return tasks;
  }

  Widget _buildTaskCard(Task task, AppDataLoaded appDataState, currentUser) {
    final assignee = appDataState.employees.where((emp) => emp.id == task.assigneeId).firstOrNull;
    final project = task.projectId != null
        ? appDataState.projects.where((p) => p.id == task.projectId).firstOrNull
        : null;

    final isOverdue = task.dueDate != null &&
        task.dueDate!.isBefore(DateTime.now()) &&
        task.status != 'completed';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: isOverdue ? 4 : 1,
      color: isOverdue ? Colors.red.shade50 : null,
      child: InkWell(
        onTap: () => context.push('/tasks/${task.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        decoration: task.status == 'completed'
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getPriorityColor(task.priority),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      task.priority.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                task.description,
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 14,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (project != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.folder, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      project.name,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.blue[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  if (assignee != null) ...[
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: AppTheme.getRoleColor(assignee.role),
                      child: Text(
                        assignee.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      assignee.name,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ] else ...[
                    Icon(Icons.person_off, size: 16, color: Colors.grey[500]),
                    const SizedBox(width: 4),
                    Text(
                      'Unassigned',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (task.dueDate != null) ...[
                    Icon(
                      Icons.schedule,
                      size: 16,
                      color: isOverdue ? Colors.red : Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isOverdue ? Colors.red : Colors.grey[600],
                        fontWeight: isOverdue ? FontWeight.bold : null,
                      ),
                    ),
                  ],
                ],
              ),
              if (RoleManager.hasPermission(currentUser, Permission.editTask) &&
                  (task.assigneeId == currentUser.id || task.createdById == currentUser.id)) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatusChip(task.status),
                    const Spacer(),
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleTaskAction(value, task),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit, size: 16),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        if (task.status != 'completed')
                          const PopupMenuItem(
                            value: 'complete',
                            child: Row(
                              children: [
                                Icon(Icons.check_circle, size: 16),
                                SizedBox(width: 8),
                                Text('Mark Complete'),
                              ],
                            ),
                          ),
                        if (task.status == 'completed')
                          const PopupMenuItem(
                            value: 'reopen',
                            child: Row(
                              children: [
                                Icon(Icons.refresh, size: 16),
                                SizedBox(width: 8),
                                Text('Reopen'),
                              ],
                            ),
                          ),
                      ],
                      child: const Icon(Icons.more_vert),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String label;

    switch (status) {
      case 'todo':
        color = Colors.grey;
        label = 'To Do';
        break;
      case 'in_progress':
        color = Colors.blue;
        label = 'In Progress';
        break;
      case 'completed':
        color = Colors.green;
        label = 'Completed';
        break;
      default:
        color = Colors.grey;
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  void _handleTaskAction(String action, Task task) {
    switch (action) {
      case 'edit':
        context.push('/tasks/${task.id}/edit');
        break;
      case 'complete':
        _updateTaskStatus(task, 'completed');
        break;
      case 'reopen':
        _updateTaskStatus(task, 'todo');
        break;
    }
  }

  void _updateTaskStatus(Task task, String newStatus) {
    final updatedTask = task.copyWith(
      status: newStatus,
      completedDate: newStatus == 'completed' ? DateTime.now() : null,
      updatedAt: DateTime.now(),
    );

    context.read<AppDataBloc>().add(UpdateTaskEvent(updatedTask));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task ${newStatus == 'completed' ? 'completed' : 'reopened'}!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority.toLowerCase()) {
      case 'high':
        return Colors.red;
      case 'medium':
        return Colors.orange;
      case 'low':
      default:
        return Colors.green;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}
