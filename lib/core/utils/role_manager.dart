import '../../../domain/entities/user.dart';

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
  
  // Task Management
  viewTasks,
  createTask,
  editTask,
  deleteTask,
  assignTask,
  
  // Leave Management
  viewLeaves,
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
}

class RoleManager {
  static const Map<String, List<Permission>> _rolePermissions = {
    'admin': [
      // Full access to everything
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
      Permission.viewTasks,
      Permission.createTask,
      Permission.editTask,
      Permission.deleteTask,
      Permission.assignTask,
      Permission.viewLeaves,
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
    ],
    'manager': [
      // Team management permissions
      Permission.viewEmployees,
      Permission.viewAllEmployees,
      Permission.viewEmployeeDetails,
      Permission.editEmployee,
      Permission.viewProjects,
      Permission.viewAllProjects,
      Permission.viewProjectDetails,
      Permission.createProject,
      Permission.editProject,
      Permission.viewTasks,
      Permission.createTask,
      Permission.editTask,
      Permission.assignTask,
      Permission.viewLeaves,
      Permission.applyLeave,
      Permission.approveLeave,
      Permission.rejectLeave,
      Permission.viewAttendance,
      Permission.viewAllAttendance,
      Permission.markAttendance,
      Permission.viewAnalytics,
      Permission.viewReports,
      Permission.generateReports,
      Permission.sendMessages,
      Permission.viewMessages,
      Permission.createChannels,
      Permission.viewProfile,
      Permission.editProfile,
      Permission.changePassword,
    ],
    'staff': [
      // Basic employee permissions
      Permission.viewTasks,
      Permission.editTask,
      Permission.applyLeave,
      Permission.viewLeaves,
      Permission.markAttendance,
      Permission.viewAttendance,
      Permission.sendMessages,
      Permission.viewMessages,
      Permission.viewProfile,
      Permission.editProfile,
      Permission.changePassword,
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
    final userRole = user.role.toLowerCase();
    
    // Define route access rules
    switch (route) {
      // Admin only routes
      case '/employees/create':
      case '/users':
      case '/logs':
      case '/settings/system':
        return userRole == 'admin';
        
      // Admin and Manager routes
      case '/employees':
      case '/projects':
      case '/analytics':
      case '/reports':
      case '/leaves/approvals':
        return userRole == 'admin' || userRole == 'manager';
        
      // All authenticated users
      case '/dashboard':
      case '/profile':
      case '/settings':
      case '/tasks':
      case '/attendance':
      case '/leaves':
      case '/chat':
        return true;
        
      default:
        return true;
    }
  }

  static List<String> getAccessibleRoutes(User user) {
    final userRole = user.role.toLowerCase();
    
    final commonRoutes = [
      '/dashboard',
      '/profile',
      '/settings',
      '/tasks',
      '/attendance',
      '/leaves',
      '/chat',
    ];
    
    final managerRoutes = [
      '/employees',
      '/projects',
      '/analytics',
      '/reports',
      '/leaves/approvals',
      '/tasks/assign',
      '/reviews',
    ];
    
    final adminRoutes = [
      '/employees/create',
      '/users',
      '/logs',
      '/settings/system',
      '/backup',
    ];
    
    switch (userRole) {
      case 'admin':
        return [...commonRoutes, ...managerRoutes, ...adminRoutes];
      case 'manager':
        return [...commonRoutes, ...managerRoutes];
      case 'staff':
      default:
        return commonRoutes;
    }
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
}
