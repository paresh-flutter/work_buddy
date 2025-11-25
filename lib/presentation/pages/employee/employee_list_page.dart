import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/app_data/app_data_bloc.dart';
import '../../blocs/auth/auth_bloc.dart';
import '../../blocs/auth/auth_state.dart';
import '../../../domain/entities/employee.dart';
import '../../../core/utils/role_manager.dart';
import '../../../core/theme/app_theme.dart';

class EmployeeListPage extends StatefulWidget {
  const EmployeeListPage({super.key});

  @override
  State<EmployeeListPage> createState() => _EmployeeListPageState();
}

class _EmployeeListPageState extends State<EmployeeListPage> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedDepartment = 'All';
  String _selectedRole = 'All';
  String _selectedStatus = 'All';
  
  final List<String> _departments = ['All', 'Engineering', 'HR', 'Marketing', 'Sales', 'Finance'];
  List<String> _getRoleOptions(String userRole) {
    final baseRoles = ['All'];
    switch (userRole.toLowerCase()) {
      case 'admin':
        return [...baseRoles, 'Admin', 'Manager', 'Staff'];
      case 'manager':
        return [...baseRoles, 'Manager', 'Staff'];
      case 'staff':
      default:
        return [...baseRoles, 'Staff'];
    }
  }
  final List<String> _statuses = ['All', 'Active', 'Inactive'];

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
                title: const Text('Employees', style: TextStyle(color: Colors.white),),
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
                //   if (RoleManager.hasPermission(currentUser, Permission.createEmployee))
                //     IconButton(
                //       icon: const Icon(Icons.person_add),
                //       onPressed: () => context.push('/employees/create'),
                //     ),
                // ],
              ),
              body: _buildBody(appDataState, currentUser),
              floatingActionButton: RoleManager.hasPermission(currentUser, Permission.createEmployee)
                  ? FloatingActionButton(
                      onPressed: () => context.push('/employees/create'),
                      backgroundColor: AppTheme.getRoleColor(currentUser.role),
                      child: const Icon(Icons.person_add, color: Colors.white),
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

    List<Employee> employees = appDataState.filteredEmployees;

    // Apply role-based filtering first
    employees = employees.where((employee) => 
      RoleManager.canViewEmployee(currentUser, employee)
    ).toList();

    // Apply user filters
    employees = _applyFilters(employees);

    return Column(
      children: [
        // Filter Bar
        _buildFilterBar(currentUser.role),
        
        // Employee Count
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            children: [
              Text(
                '${employees.length} employee${employees.length != 1 ? 's' : ''}',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (RoleManager.hasPermission(currentUser, Permission.viewAllEmployees))
                TextButton.icon(
                  onPressed: () => context.push('/employees/reports'),
                  icon: const Icon(Icons.analytics, size: 16),
                  label: const Text('Reports'),
                ),
            ],
          ),
        ),

        // Employee List
        Expanded(
          child: employees.isEmpty
              ? _buildEmptyState(currentUser)
              : RefreshIndicator(
                  onRefresh: () async {
                    context.read<AppDataBloc>().add(AppDataRefresh());
                  },
                  child: ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: employees.length,
                    itemBuilder: (context, index) {
                      final employee = employees[index];
                      return _buildEmployeeCard(employee, currentUser, appDataState);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFilterBar(String userRole) {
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
              hintText: 'Search employees...',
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
              Flexible(
                child: _buildFilterDropdown(
                  'Department',
                  _selectedDepartment,
                  _departments,
                  (value) => setState(() => _selectedDepartment = value!),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: _buildFilterDropdown(
                  'Role',
                  _selectedRole,
                  _getRoleOptions(userRole),
                  (value) => setState(() => _selectedRole = value!),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: _buildFilterDropdown(
                  'Status',
                  _selectedStatus,
                  _statuses,
                  (value) => setState(() => _selectedStatus = value!),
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
      value: value,
      isExpanded: true,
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

  List<Employee> _applyFilters(List<Employee> employees) {
    return employees.where((employee) {
      // Search filter
      if (_searchController.text.isNotEmpty) {
        final searchTerm = _searchController.text.toLowerCase();
        if (!employee.name.toLowerCase().contains(searchTerm) &&
            !employee.email.toLowerCase().contains(searchTerm) &&
            !employee.designation.toLowerCase().contains(searchTerm)) {
          return false;
        }
      }

      // Department filter
      if (_selectedDepartment != 'All' && employee.department != _selectedDepartment) {
        return false;
      }

      // Role filter
      if (_selectedRole != 'All' && employee.role.toLowerCase() != _selectedRole.toLowerCase()) {
        return false;
      }

      // Status filter
      if (_selectedStatus != 'All') {
        final isActive = employee.isActive;
        if (_selectedStatus == 'Active' && !isActive) return false;
        if (_selectedStatus == 'Inactive' && isActive) return false;
      }

      return true;
    }).toList();
  }

  Widget _buildEmployeeCard(Employee employee, currentUser, AppDataLoaded appDataState) {
    final canEdit = RoleManager.hasPermission(currentUser, Permission.editEmployee);
    final canViewDetails = RoleManager.hasPermission(currentUser, Permission.viewEmployeeDetails);

    // Get employee's recent attendance
    final recentAttendance = appDataState.attendance
        .where((a) => a.employeeId == employee.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final todayAttendance = recentAttendance.where((a) =>
      a.date.year == DateTime.now().year &&
      a.date.month == DateTime.now().month &&
      a.date.day == DateTime.now().day
    ).firstOrNull;

    // Get employee's tasks
    final employeeTasks = appDataState.tasks
        .where((t) => t.assigneeId == employee.id)
        .toList();
    final activeTasks = employeeTasks.where((t) => t.status != 'completed').length;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: canViewDetails ? () => context.push('/employees/${employee.id}') : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Profile Avatar
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: AppTheme.getRoleColor(employee.role),
                    backgroundImage: employee.profileImageUrl != null
                        ? NetworkImage(employee.profileImageUrl!)
                        : null,
                    child: employee.profileImageUrl == null
                        ? Text(
                            employee.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 16),
                  
                  // Employee Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                employee.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: employee.isActive ? Colors.green : Colors.red,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                employee.isActive ? 'Active' : 'Inactive',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          employee.designation,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${employee.department} • ${employee.role.toUpperCase()}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Actions Menu
                  if (canEdit)
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleEmployeeAction(value, employee),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'view',
                          child: Row(
                            children: [
                              Icon(Icons.visibility, size: 16),
                              SizedBox(width: 8),
                              Text('View Details'),
                            ],
                          ),
                        ),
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
                        const PopupMenuItem(
                          value: 'tasks',
                          child: Row(
                            children: [
                              Icon(Icons.task_alt, size: 16),
                              SizedBox(width: 8),
                              Text('View Tasks'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'attendance',
                          child: Row(
                            children: [
                              Icon(Icons.access_time, size: 16),
                              SizedBox(width: 8),
                              Text('Attendance'),
                            ],
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Quick Stats
              Row(
                children: [
                  Expanded(
                    child: _buildStatChip(
                      'Tasks',
                      '$activeTasks active',
                      Icons.task_alt,
                      activeTasks > 0 ? Colors.blue : Colors.grey,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildStatChip(
                      'Today',
                      _getAttendanceStatus(todayAttendance),
                      Icons.access_time,
                      _getAttendanceColor(todayAttendance),
                    ),
                  ),
                ],
              ),
              
              // Contact Info
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.email, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      employee.email,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.phone, size: 16, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    employee.phone ?? 'No phone',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(currentUser) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.people_outline,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No employees found',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    RoleManager.hasPermission(currentUser, Permission.createEmployee)
                        ? 'Add your first employee to get started'
                        : 'No employees match your search criteria',
                    style: TextStyle(
                      color: Colors.grey[500],
                    ),
                  ),
                  if (RoleManager.hasPermission(currentUser, Permission.createEmployee)) ...[
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => context.push('/employees/create'),
                      icon: const Icon(Icons.person_add),
                      label: const Text('Add Employee'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.getRoleColor(currentUser.role),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getAttendanceStatus(attendance) {
    if (attendance?.checkInTime != null && attendance?.checkOutTime != null) {
      return 'Completed';
    }
    if (attendance?.checkInTime != null) {
      return 'Working';
    }
    return 'Not checked in';
  }

  Color _getAttendanceColor(attendance) {
    if (attendance?.checkInTime != null && attendance?.checkOutTime != null) {
      return Colors.green;
    }
    if (attendance?.checkInTime != null) {
      return Colors.blue;
    }
    return Colors.grey;
  }

  void _handleEmployeeAction(String action, Employee employee) {
    switch (action) {
      case 'view':
        context.push('/employees/${employee.id}');
        break;
      case 'edit':
        context.push('/employees/${employee.id}/edit');
        break;
      case 'tasks':
        context.push('/tasks?assignee=${employee.id}');
        break;
      case 'attendance':
        context.push('/attendance/employee/${employee.id}');
        break;
    }
  }

  void _showSearchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Employees'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'Enter name, email, or designation...',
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
