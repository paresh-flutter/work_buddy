import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:work_buddy/presentation/blocs/auth/auth_event.dart';

import '../presentation/blocs/auth/auth_bloc.dart';
import '../presentation/blocs/employee/employee_bloc.dart';
import '../presentation/blocs/attendance/attendance_bloc.dart';
import '../presentation/blocs/leave/leave_bloc.dart';
import '../presentation/blocs/project/project_bloc.dart';
import '../presentation/blocs/task/task_bloc.dart';
import '../presentation/blocs/notification/notification_bloc.dart';
import '../presentation/blocs/app_data/app_data_bloc.dart';
import 'services/data_sync_service.dart';
import 'di/injection_container.dart' as di;
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class WorkBuddyApp extends StatelessWidget {
  const WorkBuddyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final authBloc = di.sl<AuthBloc>()..add(AuthCheckRequested());
    final dataSyncService = DataSyncService();
    
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(
          value: authBloc,
        ),
        BlocProvider<AppDataBloc>(
          create: (context) => AppDataBloc(dataSyncService),
        ),
        BlocProvider<EmployeeBloc>(
          create: (context) => di.sl<EmployeeBloc>(),
        ),
        BlocProvider<AttendanceBloc>(
          create: (context) => di.sl<AttendanceBloc>(),
        ),
        BlocProvider<LeaveBloc>(
          create: (context) => di.sl<LeaveBloc>(),
        ),
        BlocProvider<ProjectBloc>(
          create: (context) => di.sl<ProjectBloc>(),
        ),
        BlocProvider<TaskBloc>(
          create: (context) => di.sl<TaskBloc>(),
        ),
        BlocProvider<NotificationBloc>(
          create: (context) => di.sl<NotificationBloc>(),
        ),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812), // iPhone 11 Pro design size
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp.router(
            title: 'Work Buddy',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            routerConfig: AppRouter.createRouter(authBloc),
          );
        },
      ),
    );
  }
}
