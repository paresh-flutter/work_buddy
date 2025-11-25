import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:work_buddy/presentation/blocs/auth/auth_state.dart';
import 'package:work_buddy/presentation/pages/chat/chat_page.dart';
import 'package:work_buddy/presentation/pages/task/task_kanban_page.dart';

import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/splash_page.dart';
import '../../presentation/pages/dashboard/dashboard_page.dart';
import '../../presentation/pages/employee/employee_list_page.dart';
import '../../presentation/pages/employee/employee_detail_page.dart';
import '../../presentation/pages/employee/employee_form_page.dart';
import '../../presentation/pages/attendance/attendance_page.dart';
import '../../presentation/pages/attendance/attendance_history_page.dart';
import '../../presentation/pages/leave/leave_list_page.dart';
import '../../presentation/pages/leave/leave_form_page.dart';
import '../../presentation/pages/leave/leave_approval_page.dart';
import '../../presentation/pages/project/project_list_page.dart';
import '../../presentation/pages/project/project_detail_page.dart';
import '../../presentation/pages/project/project_form_page.dart';
import '../../presentation/pages/task/task_list_page.dart';
import '../../presentation/pages/task/task_detail_page.dart';
import '../../presentation/pages/task/task_form_page.dart';
import '../../presentation/pages/chat/chat_detail_page.dart';
import '../../presentation/pages/analytics/analytics_page.dart';
import '../../presentation/pages/settings/settings_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../utils/role_manager.dart';
// Additional pages
import '../../presentation/pages/reports/reports_page.dart';
import '../../presentation/pages/admin/user_management_page.dart';
import '../../presentation/pages/admin/system_logs_page.dart';
import '../../presentation/pages/task/task_assign_page.dart';
import '../../presentation/pages/performance/performance_review_page.dart';
import '../../presentation/pages/reports/team_reports_page.dart';
import '../../presentation/pages/timesheet/timesheet_page.dart';
import '../../presentation/pages/payroll/payslips_page.dart';
import '../../presentation/pages/reports/submit_report_page.dart';
import '../../presentation/pages/support/support_page.dart';
import '../../presentation/pages/activity/activities_page.dart';
import '../../presentation/pages/activity/team_activities_page.dart';
import '../../presentation/pages/error/unauthorized_page.dart';

class AppRouter {
  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: '/splash',
      refreshListenable: GoRouterRefreshStream(authBloc.stream),
      redirect: (context, state) {
        final authState = authBloc.state;
        final isLoggedIn = authState is AuthAuthenticated;
        final isLoggingIn = state.matchedLocation == '/login';
        final isSplash = state.matchedLocation == '/splash';

        // If user is not logged in and not on login/splash page, redirect to login
        if (!isLoggedIn && !isLoggingIn && !isSplash) {
          return '/login';
        }
        
        // If user is logged in and on login/splash page, redirect to dashboard
        if (isLoggedIn && (isLoggingIn || isSplash)) {
          return '/dashboard';
        }

        // Role-based route access control
        if (isLoggedIn && authState is AuthAuthenticated) {
          final user = authState.user;
          final currentRoute = state.matchedLocation;
          
          // Check if user has access to the current route
          if (!RoleManager.canAccessRoute(user, currentRoute)) {
            // Redirect to unauthorized page if user doesn't have access
            return '/unauthorized';
          }
        }
        
        return null;
      },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardPage(),
      ),
      GoRoute(
        path: '/employees',
        builder: (context, state) => const EmployeeListPage(),
        routes: [
          GoRoute(
            path: 'create', // ✅ Correct → no starting "/"
            builder: (context, state) => const EmployeeFormPage(),
          ),
          GoRoute(
            path: ':id',
            builder: (context, state) => EmployeeDetailPage(
              employeeId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: ':id/edit',
            builder: (context, state) => EmployeeFormPage(
              employeeId: state.pathParameters['id'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/attendance',
        name: 'attendance',
        builder: (context, state) => const AttendancePage(),
        routes: [
          GoRoute(
            path: 'history', // ✅ no leading slash
            name: 'attendance-history',
            builder: (context, state) => const AttendanceHistoryPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/leaves',
        name: 'leaves',
        builder: (context, state) => const LeaveListPage(),
        routes: [
          GoRoute(
            path: 'apply',
            name: 'leave-apply',
            builder: (context, state) => const LeaveFormPage(),
          ),
          GoRoute(
            path: 'approvals',
            name: 'leave-approvals',
            builder: (context, state) => const LeaveApprovalPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/projects',
        name: 'projects',
        builder: (context, state) => const ProjectListPage(),
        routes: [
          GoRoute(
            path: 'create',
            name: 'project-create',
            builder: (context, state) => const ProjectFormPage(),
          ),
          GoRoute(
            path: ':id',
            name: 'project-detail',
            builder: (context, state) => ProjectDetailPage(
              projectId: state.pathParameters['id']!,
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/tasks',
        name: 'tasks',
        builder: (context, state) => const TaskListPage(),
        routes: [
          GoRoute(
            path: 'create',
            name: 'task-create',
            builder: (context, state) => const TaskFormPage(),
          ),
          GoRoute(
            path: 'kanban',
            name: 'task-kanban',
            builder: (context, state) => const TaskKanbanPage(),
          ),
          GoRoute(
            path: ':id',
            name: 'task-detail',
            builder: (context, state) => TaskDetailPage(
              taskId: state.pathParameters['id']!,
            ),
          ),
          GoRoute(
            path: ':id/edit',
            name: 'task-edit',
            builder: (context, state) => TaskFormPage(
              taskId: state.pathParameters['id'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/analytics',
        name: 'analytics',
        builder: (context, state) => const AnalyticsPage(),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) => const ChatPage(),
        routes: [
          GoRoute(
            path: ':id',
            name: 'chat-detail',
            builder: (context, state) => ChatDetailPage(
              chatId: state.pathParameters['id']!,
              chatType: state.uri.queryParameters['type'] ?? 'direct',
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      // Additional routes for dashboard actions
      GoRoute(
        path: '/employees/add',
        name: 'employee-add',
        builder: (context, state) => const EmployeeFormPage(),
      ),
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsPage(),
      ),
      GoRoute(
        path: '/users',
        name: 'users',
        builder: (context, state) => const UserManagementPage(),
      ),
      GoRoute(
        path: '/logs',
        name: 'logs',
        builder: (context, state) => const SystemLogsPage(),
      ),
      GoRoute(
        path: '/tasks/assign',
        name: 'task-assign',
        builder: (context, state) => const TaskAssignPage(),
      ),
      GoRoute(
        path: '/reviews',
        name: 'reviews',
        builder: (context, state) => const PerformanceReviewPage(),
      ),
      GoRoute(
        path: '/reports/team',
        name: 'team-reports',
        builder: (context, state) => const TeamReportsPage(),
      ),
      GoRoute(
        path: '/timesheet',
        name: 'timesheet',
        builder: (context, state) => const TimesheetPage(),
      ),
      GoRoute(
        path: '/leaves/apply',
        name: 'leave-apply-direct',
        builder: (context, state) => const LeaveFormPage(),
      ),
      GoRoute(
        path: '/payslips',
        name: 'payslips',
        builder: (context, state) => const PayslipsPage(),
      ),
      GoRoute(
        path: '/reports/submit',
        name: 'submit-report',
        builder: (context, state) => const SubmitReportPage(),
      ),
      GoRoute(
        path: '/support',
        name: 'support',
        builder: (context, state) => const SupportPage(),
      ),
      GoRoute(
        path: '/activities',
        name: 'activities',
        builder: (context, state) => const ActivitiesPage(),
      ),
      GoRoute(
        path: '/activities/team',
        name: 'team-activities',
        builder: (context, state) => const TeamActivitiesPage(),
      ),
      GoRoute(
        path: '/unauthorized',
        name: 'unauthorized',
        builder: (context, state) => const UnauthorizedPage(),
      ),
    ],
    );
  }
}

// Helper class to make GoRouter listen to AuthBloc state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
      (dynamic _) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
