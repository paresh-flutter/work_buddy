import '../../../domain/entities/user.dart';
import '../../../domain/entities/employee.dart';
import '../../../domain/entities/project.dart';
import '../../../domain/entities/task.dart';

enum Permission {
  // Employee Management
  viewEmployees,
  viewAllEmployees,
  viewEmployeeDetails,
  createEmployee,
  editEmployee,
  deleteEmployee,
  
  // Project Management
  viewProjects,
  viewAllProjects,
  viewProjectDetails,
  createProject,
  editProject,
  deleteProject,
  manageProjectMembers,
  
  // Task Management - Enhanced Jira-like permissions
  viewTasks,
  viewAllTasks,
  createTask,
  editTask,
  editAllTasks,
  deleteTask,
  deleteAllTasks,
  assignTask,
  reassignTask,
  transitionTaskStatus,
  closeTask,
  reopenTask,
  commentOnTask,
  viewTaskComments,
  
  // Leave Management
  viewLeaves,
  viewAllLeaves,
  applyLeave,
  approveLeave,
  rejectLeave,
  
  // Attendance Management
  viewAttendance,
  viewAllAttendance,
  markAttendance,
  editAttendance,
  
  // Analytics & Reports
  viewAnalytics,
  viewReports,
  generateReports,
  viewTeamAnalytics,
  
  // System Administration
  manageUsers,
  systemSettings,
  viewLogs,
  backupData,
  
  // Communication
  sendMessages,
  viewMessages,
  createChannels,
  
  // Profile Management
  viewProfile,
  editProfile,
  changePassword,
  
  // Dashboard & Navigation
  viewDashboard,
  viewTeamDashboard,
  viewAdminDashboard,
}

class RoleManager {
  static const Map<String, List<Permission>> _rolePermissions = {
    'admin': [
      // Full access to everything - Jira Administrator equivalent
      Permission.viewEmployees,
      Permission.viewAllEmployees,
      Permission.viewEmployeeDetails,
      Permission.createEmployee,
      Permission.editEmployee,
      Permission.deleteEmployee,
      Permission.viewProjects,
      Permission.viewAllProjects,
      Permission.viewProjectDetails,
      Permission.createProject,
      Permission.editProject,
      Permission.deleteProject,
      Permission.manageProjectMembers,
      Permission.viewTasks,
      Permission.viewAllTasks,
      Permission.createTask,
      Permission.editTask,
      Permission.editAllTasks,
      Permission.deleteTask,
      Permission.deleteAllTasks,
      Permission.assignTask,
      Permission.reassignTask,
      Permission.transitionTaskStatus,
      Permission.closeTask,
      Permission.reopenTask,
      Permission.commentOnTask,
      Permission.viewTaskComments,
      Permission.viewLeaves,
      Permission.viewAllLeaves,
      Permission.applyLeave,
      Permission.approveLeave,
      Permission.rejectLeave,
      Permission.viewAttendance,
      Permission.viewAllAttendance,
      Permission.markAttendance,
      Permission.editAttendance,
      Permission.viewAnalytics,
      Permission.viewReports,
      Permission.generateReports,
      Permission.viewTeamAnalytics,
      Permission.manageUsers,
      Permission.systemSettings,
      Permission.viewLogs,
      Permission.backupData,
      Permission.sendMessages,
      Permission.viewMessages,
      Permission.createChannels,
      Permission.viewProfile,
      Permission.editProfile,
      Permission.changePassword,
      Permission.viewDashboard,
      Permission.viewTeamDashboard,
      Permission.viewAdminDashboard,
    ],
    'manager': [
      // Team management permissions - Jira Project Administrator equivalent
      Permission.viewEmployees,
      Permission.viewAllEmployees,
      Permission.viewEmployeeDetails,
      Permission.editEmployee,
      Permission.viewProjects,
      Permission.viewAllProjects,
      Permission.viewProjectDetails,
      Permission.createProject,
      Permission.editProject,
      Permission.manageProjectMembers,
      Permission.viewTasks,
      Permission.viewAllTasks,
      Permission.createTask,
      Permission.editTask,
      Permission.editAllTasks,
      Permission.assignTask,
      Permission.reassignTask,
      Permission.transitionTaskStatus,
      Permission.closeTask,
      Permission.reopenTask,
      Permission.commentOnTask,
      Permission.viewTaskComments,
      Permission.viewLeaves,
      Permission.viewAllLeaves,
      Permission.applyLeave,
      Permission.approveLeave,
      Permission.rejectLeave,
      Permission.viewAttendance,
      Permission.viewAllAttendance,
      Permission.markAttendance,
      Permission.viewAnalytics,
      Permission.viewReports,
      Permission.generateReports,
      Permission.viewTeamAnalytics,
      Permission.sendMessages,
      Permission.viewMessages,
      Permission.createChannels,
      Permission.viewProfile,
      Permission.editProfile,
      Permission.changePassword,
      Permission.viewDashboard,
      Permission.viewTeamDashboard,
    ],
    'staff': [
      // Basic employee permissions - Jira User equivalent
      Permission.viewTasks,
      Permission.createTask, // Can create tasks for themselves
      Permission.editTask, // Only own tasks
      Permission.transitionTaskStatus, // Only own tasks
      Permission.commentOnTask,
      Permission.viewTaskComments,
      Permission.viewProjects, // Only assigned projects
      Permission.viewProjectDetails, // Only assigned projects
      Permission.applyLeave,
      Permission.viewLeaves, // Only own leaves
      Permission.markAttendance,
      Permission.viewAttendance, // Only own attendance
      Permission.sendMessages,
      Permission.viewMessages,
      Permission.viewProfile,
      Permission.editProfile,
      Permission.changePassword,
      Permission.viewDashboard,
    ],
  };

  static bool hasPermission(User user, Permission permission) {
    final userRole = user.role.toLowerCase();
    final permissions = _rolePermissions[userRole] ?? [];
    return permissions.contains(permission);
  }

  static List<Permission> getUserPermissions(User user) {
    final userRole = user.role.toLowerCase();
    return _rolePermissions[userRole] ?? [];
  }

  static bool canAccessRoute(User user, String route) {
    // Extract base route for nested routes
    final baseRoute = route.split('?').first.split('/').take(2).join('/');
    
    // Define route access rules based on Jira-like permissions
    switch (baseRoute) {
      // Admin only routes - System Administration
      case '/employees/create':
      case '/employees/add':
      case '/users':
      case '/logs':
      case '/settings/system':
      case '/backup':
        return hasPermission(user, Permission.manageUsers) || 
               hasPermission(user, Permission.systemSettings);
        
      // Admin and Manager routes - Team Management
      case '/employees':
      case '/analytics':
      case '/reports':
      case '/leaves/approvals':
      case '/tasks/assign':
      case '/reviews':
      case '/activities/team':
        return hasPermission(user, Permission.viewAllEmployees) || 
               hasPermission(user, Permission.viewTeamAnalytics);
      
      // Project routes - Role-based access
      case '/projects':
        return hasPermission(user, Permission.viewProjects);
        
      // All authenticated users - Basic features
      case '/dashboard':
      case '/profile':
      case '/settings':
      case '/tasks':
      case '/attendance':
      case '/leaves':
      case '/chat':
      case '/timesheet':
      case '/payslips':
      case '/support':
      case '/activities':
        return hasPermission(user, Permission.viewDashboard);
        
      default:
        // For specific routes, check detailed permissions
        if (route.startsWith('/employees/') && route.contains('/')) {
          return hasPermission(user, Permission.viewAllEmployees);
        }
        if (route.startsWith('/projects/') && route.contains('/')) {
          return hasPermission(user, Permission.viewProjects);
        }
        if (route.startsWith('/tasks/') && route.contains('/')) {
          return hasPermission(user, Permission.viewTasks);
        }
        return hasPermission(user, Permission.viewDashboard);
    }
  }

  static List<String> getAccessibleRoutes(User user) {
    List<String> routes = [];
    
    // Basic routes for all authenticated users
    if (hasPermission(user, Permission.viewDashboard)) {
      routes.addAll([
        '/dashboard',
        '/profile',
        '/settings',
        '/tasks',
        '/attendance',
        '/leaves',
        '/chat',
      ]);
    }
    
    // Project management routes
    if (hasPermission(user, Permission.viewProjects)) {
      routes.add('/projects');
    }
    
    // Team management routes
    if (hasPermission(user, Permission.viewAllEmployees)) {
      routes.addAll([
        '/employees',
        '/analytics',
        '/reports',
        '/leaves/approvals',
        '/tasks/assign',
        '/reviews',
      ]);
    }
    
    // Admin-only routes
    if (hasPermission(user, Permission.manageUsers)) {
      routes.addAll([
        '/employees/create',
        '/users',
        '/logs',
        '/settings/system',
        '/backup',
      ]);
    }
    
    return routes;
  }

  static String getRoleDisplayName(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 'Administrator';
      case 'manager':
        return 'Manager';
      case 'staff':
        return 'Staff Member';
      default:
        return 'Employee';
    }
  }

  static List<String> getAvailableRoles() {
    return ['admin', 'manager', 'staff'];
  }

  static bool canManageUser(User currentUser, User targetUser) {
    final currentRole = currentUser.role.toLowerCase();
    final targetRole = targetUser.role.toLowerCase();
    
    // Admin can manage everyone
    if (currentRole == 'admin') return true;
    
    // Manager can manage staff but not other managers or admins
    if (currentRole == 'manager' && targetRole == 'staff') return true;
    
    // Users can only manage themselves
    return currentUser.id == targetUser.id;
  }

  static int getRoleHierarchy(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return 3;
      case 'manager':
        return 2;
      case 'staff':
        return 1;
      default:
        return 0;
    }
  }

  static bool isHigherRole(String role1, String role2) {
    return getRoleHierarchy(role1) > getRoleHierarchy(role2);
  }

  static bool canViewEmployee(User currentUser, Employee employee) {
    final currentRole = currentUser.role.toLowerCase();
    final employeeRole = employee.role.toLowerCase();
    
    // Admin can view everyone
    if (currentRole == 'admin') return true;
    
    // Manager can view staff and other managers
    if (currentRole == 'manager' && (employeeRole == 'staff' || employeeRole == 'manager')) {
      return true;
    }
    
    // Staff can only view themselves and other staff
    if (currentRole == 'staff') {
      return employeeRole == 'staff' || employee.id == currentUser.id;
    }
    
    return false;
  }

  static bool canViewProject(User currentUser, Project project) {
    // Admin and Manager can view all projects
    if (hasPermission(currentUser, Permission.viewAllProjects)) return true;
    
    // Staff can only view projects they're assigned to
    if (hasPermission(currentUser, Permission.viewProjects)) {
      return project.teamMembers.contains(currentUser.id);
    }
    
    return false;
  }

  static bool canViewTask(User currentUser, Task task) {
    // Check if user has permission to view all tasks
    if (hasPermission(currentUser, Permission.viewAllTasks)) return true;
    
    // Staff can view tasks assigned to them or created by them
    return task.assigneeId == currentUser.id || task.createdById == currentUser.id;
  }
  
  // Enhanced task management methods
  static bool canEditTask(User currentUser, Task task) {
    // Admin and managers can edit all tasks
    if (hasPermission(currentUser, Permission.editAllTasks)) return true;
    
    // Users can edit their own tasks if they have edit permission
    if (hasPermission(currentUser, Permission.editTask)) {
      return task.assigneeId == currentUser.id || task.createdById == currentUser.id;
    }
    
    return false;
  }
  
  static bool canDeleteTask(User currentUser, Task task) {
    // Admin can delete all tasks
    if (hasPermission(currentUser, Permission.deleteAllTasks)) return true;
    
    // Managers can delete tasks in their projects
    if (hasPermission(currentUser, Permission.deleteTask)) {
      return task.createdById == currentUser.id;
    }
    
    return false;
  }
  
  static bool canAssignTask(User currentUser, Task task) {
    // Check if user has task assignment permissions
    return hasPermission(currentUser, Permission.assignTask) || 
           hasPermission(currentUser, Permission.reassignTask);
  }
  
  static bool canTransitionTaskStatus(User currentUser, Task task) {
    // Admin and managers can transition any task
    if (hasPermission(currentUser, Permission.editAllTasks)) return true;
    
    // Users can transition their own tasks
    if (hasPermission(currentUser, Permission.transitionTaskStatus)) {
      return task.assigneeId == currentUser.id;
    }
    
    return false;
  }
  
  static bool canCloseTask(User currentUser, Task task) {
    // Check close task permission
    if (hasPermission(currentUser, Permission.closeTask)) {
      // Admin and managers can close any task
      if (hasPermission(currentUser, Permission.editAllTasks)) return true;
      
      // Users can close their own tasks
      return task.assigneeId == currentUser.id;
    }
    
    return false;
  }
  
  // Project-specific role management
  static bool canManageProjectMembers(User currentUser, Project project) {
    return hasPermission(currentUser, Permission.manageProjectMembers);
  }
  
  static bool canEditProject(User currentUser, Project project) {
    // Admin can edit all projects
    if (hasPermission(currentUser, Permission.editProject)) {
      // Check if user is project manager or admin
      return hasPermission(currentUser, Permission.viewAllProjects) || 
             project.managerId == currentUser.id;
    }
    
    return false;
  }
  
  // Dashboard customization based on role
  static List<String> getAvailableDashboardWidgets(User user) {
    List<String> widgets = ['my_tasks', 'my_attendance', 'my_leaves'];
    
    if (hasPermission(user, Permission.viewTeamAnalytics)) {
      widgets.addAll(['team_performance', 'project_progress', 'team_tasks']);
    }
    
    if (hasPermission(user, Permission.viewAnalytics)) {
      widgets.addAll(['system_analytics', 'user_management', 'system_health']);
    }
    
    return widgets;
  }
  
  // Feature visibility control
  static bool shouldShowFeature(User user, String feature) {
    switch (feature) {
      case 'employee_management':
        return hasPermission(user, Permission.viewAllEmployees);
      case 'project_creation':
        return hasPermission(user, Permission.createProject);
      case 'task_assignment':
        return hasPermission(user, Permission.assignTask);
      case 'analytics':
        return hasPermission(user, Permission.viewAnalytics);
      case 'user_management':
        return hasPermission(user, Permission.manageUsers);
      case 'system_settings':
        return hasPermission(user, Permission.systemSettings);
      case 'team_reports':
        return hasPermission(user, Permission.viewTeamAnalytics);
      default:
        return true;
    }
  }
  
  // Get role-appropriate task statuses
  static List<String> getAvailableTaskStatuses(User user, Task? task) {
    List<String> statuses = ['todo', 'in_progress'];
    
    // All users can mark tasks as completed if they can transition status
    if (task != null && canTransitionTaskStatus(user, task)) {
      statuses.add('completed');
    }
    
    // Managers and admins can set additional statuses
    if (hasPermission(user, Permission.editAllTasks)) {
      statuses.addAll(['on_hold', 'cancelled', 'review']);
    }
    
    return statuses;
  }
  
  // Get role-appropriate priority levels
  static List<String> getAvailablePriorities(User user) {
    List<String> priorities = ['low', 'medium'];
    
    // Managers and admins can set high priority
    if (hasPermission(user, Permission.assignTask)) {
      priorities.add('high');
    }
    
    // Only admins can set critical priority
    if (hasPermission(user, Permission.editAllTasks)) {
      priorities.add('critical');
    }
    
    return priorities;
  }
  
  // Check if user can view specific employee data
  static bool canViewEmployeeData(User currentUser, Employee employee, String dataType) {
    // Admin can view all data
    if (hasPermission(currentUser, Permission.viewAllEmployees)) return true;
    
    // Users can view their own data
    if (employee.id == currentUser.id) return true;
    
    // Managers can view team member data based on data type
    if (hasPermission(currentUser, Permission.viewEmployeeDetails)) {
      switch (dataType) {
        case 'basic_info':
        case 'contact':
        case 'role':
          return true;
        case 'salary':
        case 'performance':
          return hasPermission(currentUser, Permission.viewTeamAnalytics);
        default:
          return false;
      }
    }
    
    return false;
  }
}
