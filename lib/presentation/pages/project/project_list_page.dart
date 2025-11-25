import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../../domain/entities/project.dart';
import '../../../domain/entities/user.dart';
import '../../../core/utils/role_manager.dart';
import '../../../core/theme/app_theme.dart';

class ProjectListPage extends StatefulWidget {
  const ProjectListPage({super.key});

  @override
  State<ProjectListPage> createState() => _ProjectListPageState();
}

class _ProjectListPageState extends State<ProjectListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedStatus = 'All';
  String _selectedPriority = 'All';
  
  final List<String> _statuses = ['All', 'Active', 'Completed', 'On Hold', 'Cancelled'];
  final List<String> _priorities = ['All', 'High', 'Medium', 'Low'];

  @override
  void dispose() {
    _searchController.dispose();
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
                title: const Text('Projects', style: TextStyle(color: Colors.white),),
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
                // actions: [
                //   IconButton(
                //     icon: const Icon(Icons.search),
                //     onPressed: () => _showSearchDialog(context),
                //   ),
                //   if (RoleManager.hasPermission(currentUser, Permission.viewTeamAnalytics))
                //     IconButton(
                //       icon: const Icon(Icons.analytics),
                //       onPressed: () => context.push('/analytics'),
                //       tooltip: 'Project Analytics',
                //     ),
                //   if (RoleManager.hasPermission(currentUser, Permission.createProject))
                //     IconButton(
                //       icon: const Icon(Icons.add),
                //       onPressed: () => context.push('/projects/create'),
                //     ),
                // ],
              ),
              body: _buildBody(appDataState, currentUser),
              floatingActionButton: RoleManager.hasPermission(currentUser, Permission.createProject)
                  ? FloatingActionButton(
                      onPressed: () => context.push('/projects/create'),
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

    List<Project> projects = appDataState.filteredProjects;

    // Apply role-based filtering first
    projects = projects.where((project) => 
      RoleManager.canViewProject(currentUser, project)
    ).toList();

    // Apply user filters
    projects = _applyFilters(projects);

    return Column(
      children: [
        // Filter Bar
        _buildFilterBar(),
        
        // Project Count and View Options
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Text(
                '${projects.length} project${projects.length != 1 ? 's' : ''}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.view_kanban),
                onPressed: () => context.push('/projects/kanban'),
                tooltip: 'Kanban View',
              ),
              // if (RoleManager.hasPermission(currentUser, Permission.viewAllProjects))
              //   IconButton(
              //     icon: const Icon(Icons.analytics),
              //     onPressed: () => context.push('/projects/analytics'),
              //     tooltip: 'Analytics',
              //   ),
            ],
          ),
        ),

        // Project List
        Expanded(
          child: projects.isEmpty
              ? _buildEmptyState(currentUser)
              : RefreshIndicator(
                  onRefresh: () async {
                    context.read<AppDataBloc>().add(AppDataRefresh());
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: projects.length,
                    itemBuilder: (context, index) {
                      final project = projects[index];
                      return _buildProjectCard(project, currentUser, appDataState);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Column(
        children: [
          // Search Bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search projects...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (value) => setState(() {}),
          ),
          const SizedBox(height: 12),
          
          // Filter Dropdowns
          Row(
            children: [
              Expanded(
                child: _buildFilterDropdown(
                  'Status',
                  _selectedStatus,
                  _statuses,
                  (value) => setState(() => _selectedStatus = value!),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildFilterDropdown(
                  'Priority',
                  _selectedPriority,
                  _priorities,
                  (value) => setState(() => _selectedPriority = value!),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String value,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item, style: const TextStyle(fontSize: 14)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  List<Project> _applyFilters(List<Project> projects) {
    return projects.where((project) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        if (!project.name.toLowerCase().contains(searchTerm) &&
            !project.description.toLowerCase().contains(searchTerm)) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus != 'All' && project.status.toLowerCase() != _selectedStatus.toLowerCase()) {
        return false;
      }

      // Priority filter
      if (_selectedPriority != 'All' && project.priority.toLowerCase() != _selectedPriority.toLowerCase()) {
        return false;
      }

      return true;
    }).toList();
  }

  Widget _buildProjectCard(Project project, currentUser, AppDataLoaded appDataState) {
    final canEdit = RoleManager.canEditProject(currentUser, project);
    final canViewDetails = RoleManager.hasPermission(currentUser, Permission.viewProjectDetails);
    final canManageMembers = RoleManager.canManageProjectMembers(currentUser, project);

    // Get project tasks
    final projectTasks = appDataState.tasks
        .where((t) => t.projectId == project.id)
        .toList();
    final totalTasks = projectTasks.length;
    final completedTasks = projectTasks.where((t) => t.status == 'completed').length;

    // Get team members
    final teamMembers = appDataState.employees
        .where((e) => project.teamMembers.contains(e.id))
        .toList();

    // Calculate days remaining
    final daysRemaining = project.endDate?.difference(DateTime.now()).inDays;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      child: InkWell(
        onTap: canViewDetails ? () => context.push('/projects/${project.id}') : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          project.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          project.description,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _getStatusColor(project.status),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          project.status.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getPriorityColor(project.priority).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _getPriorityColor(project.priority).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          project.priority.toUpperCase(),
                          style: TextStyle(
                            color: _getPriorityColor(project.priority),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (canEdit || canManageMembers || canViewDetails)
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleProjectAction(value, project),
                      itemBuilder: (context) => _buildProjectMenuItems(currentUser, project),
                      child: const Icon(Icons.more_vert),
                    ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Progress Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progress',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[700],
                        ),
                      ),
                      Text(
                        '${(project.progress * 100).toInt()}%',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: _getProgressColor(project.progress),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: project.progress,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _getProgressColor(project.progress),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Stats Row
              Row(
                children: [
                  Expanded(
                    child: _buildStatItem(
                      'Tasks',
                      '$completedTasks/$totalTasks',
                      Icons.task_alt,
                      totalTasks > 0 ? Colors.blue : Colors.grey,
                    ),
                  ),
                  Expanded(
                    child: _buildStatItem(
                      'Team',
                      '${teamMembers.length} members',
                      Icons.group,
                      teamMembers.isNotEmpty ? Colors.green : Colors.grey,
                    ),
                  ),
                  if (daysRemaining != null)
                    Expanded(
                      child: _buildStatItem(
                        'Due',
                        daysRemaining > 0 
                            ? '$daysRemaining days'
                            : daysRemaining == 0 
                                ? 'Today'
                                : '${-daysRemaining} days overdue',
                        Icons.schedule,
                        daysRemaining >= 0 ? Colors.orange : Colors.red,
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Team Avatars
              if (teamMembers.isNotEmpty) ...[
                Row(
                  children: [
                    Text(
                      'Team:',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SizedBox(
                        height: 32,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: teamMembers.take(5).length + (teamMembers.length > 5 ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index < 5 && index < teamMembers.length) {
                              final member = teamMembers[index];
                              return Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: CircleAvatar(
                                  radius: 16,
                                  backgroundColor: AppTheme.getRoleColor(member.role),
                                  child: Text(
                                    member.name.substring(0, 1).toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              );
                            } else {
                              return CircleAvatar(
                                radius: 16,
                                backgroundColor: Colors.grey[300],
                                child: Text(
                                  '+${teamMembers.length - 5}',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ),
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

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(currentUser) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.work_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No projects found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            RoleManager.hasPermission(currentUser, Permission.createProject)
                ? 'Create your first project to get started'
                : 'No projects match your search criteria',
            style: TextStyle(
              color: Colors.grey[500],
            ),
          ),
          if (RoleManager.hasPermission(currentUser, Permission.createProject)) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => context.push('/projects/create'),
              icon: const Icon(Icons.add),
              label: const Text('Create Project'),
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return Colors.green;
      case 'completed':
        return Colors.blue;
      case 'on_hold':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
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

  Color _getProgressColor(double progress) {
    if (progress >= 0.8) return Colors.green;
    if (progress >= 0.5) return Colors.orange;
    return Colors.red;
  }


  List<PopupMenuEntry<String>> _buildProjectMenuItems(User currentUser, Project project) {
    List<PopupMenuEntry<String>> items = [];
    
    // View details option
    if (RoleManager.hasPermission(currentUser, Permission.viewProjectDetails)) {
      items.add(const PopupMenuItem(
        value: 'view',
        child: Row(
          children: [
            Icon(Icons.visibility, size: 16),
            SizedBox(width: 8),
            Text('View Details'),
          ],
        ),
      ));
    }
    
    // Edit option
    if (RoleManager.canEditProject(currentUser, project)) {
      items.add(const PopupMenuItem(
        value: 'edit',
        child: Row(
          children: [
            Icon(Icons.edit, size: 16),
            SizedBox(width: 8),
            Text('Edit Project'),
          ],
        ),
      ));
    }
    
    // Manage members option
    if (RoleManager.canManageProjectMembers(currentUser, project)) {
      items.add(const PopupMenuItem(
        value: 'members',
        child: Row(
          children: [
            Icon(Icons.group, size: 16),
            SizedBox(width: 8),
            Text('Manage Members'),
          ],
        ),
      ));
    }
    
    // Create task option
    if (RoleManager.hasPermission(currentUser, Permission.createTask)) {
      items.add(const PopupMenuItem(
        value: 'create_task',
        child: Row(
          children: [
            Icon(Icons.add_task, size: 16),
            SizedBox(width: 8),
            Text('Create Task'),
          ],
        ),
      ));
    }
    
    // Analytics option for managers/admins
    if (RoleManager.hasPermission(currentUser, Permission.viewTeamAnalytics)) {
      items.add(const PopupMenuItem(
        value: 'analytics',
        child: Row(
          children: [
            Icon(Icons.analytics, size: 16),
            SizedBox(width: 8),
            Text('View Analytics'),
          ],
        ),
      ));
    }
    
    // Delete option for admins
    if (RoleManager.hasPermission(currentUser, Permission.deleteProject)) {
      if (items.isNotEmpty) items.add(const PopupMenuDivider());
      items.add(const PopupMenuItem(
        value: 'delete',
        child: Row(
          children: [
            Icon(Icons.delete, size: 16, color: Colors.red),
            SizedBox(width: 8),
            Text('Delete', style: TextStyle(color: Colors.red)),
          ],
        ),
      ));
    }
    
    return items;
  }
  
  void _handleProjectAction(String action, Project project) {
    switch (action) {
      case 'view':
        context.push('/projects/${project.id}');
        break;
      case 'edit':
        context.push('/projects/${project.id}/edit');
        break;
      case 'members':
        context.push('/projects/${project.id}/members');
        break;
      case 'create_task':
        context.push('/tasks/create?projectId=${project.id}');
        break;
      case 'analytics':
        context.push('/analytics?projectId=${project.id}');
        break;
      case 'delete':
        _showDeleteConfirmation(project);
        break;
    }
  }
  
  void _showDeleteConfirmation(Project project) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Project'),
        content: Text('Are you sure you want to delete "${project.name}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteProject(project);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
  
  void _deleteProject(Project project) {
    context.read<AppDataBloc>().add(DeleteProjectEvent(project.id));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Project deleted successfully!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Projects'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter project name or description...',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          onChanged: (value) => setState(() {}),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _searchController.clear();
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text('Clear'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}
