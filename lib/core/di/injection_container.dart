import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

// Domain - Repositories
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/employee_repository.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../domain/repositories/project_repository.dart';
import '../../domain/repositories/task_repository.dart';

// Data - Repository Implementations
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/employee_repository_impl.dart';
import '../../data/repositories/attendance_repository_impl.dart';
import '../../data/repositories/leave_repository_impl.dart';
import '../../data/repositories/project_repository_impl.dart';
import '../../data/repositories/task_repository_impl.dart';

// Data - Data Sources
import '../../data/datasources/auth_local_datasource.dart';
import '../../data/datasources/auth_remote_datasource.dart';
import '../../data/datasources/employee_local_datasource.dart';
import '../../data/datasources/employee_remote_datasource.dart';
import '../../data/datasources/attendance_local_datasource.dart';
import '../../data/datasources/attendance_remote_datasource.dart';
import '../../data/datasources/leave_local_datasource.dart';
import '../../data/datasources/leave_remote_datasource.dart';
import '../../data/datasources/project_local_datasource.dart';
import '../../data/datasources/project_remote_datasource.dart';
import '../../data/datasources/task_local_datasource.dart';
import '../../data/datasources/task_remote_datasource.dart';

// Domain - Use Cases
import '../../domain/usecases/auth/login_usecase.dart';
import '../../domain/usecases/auth/logout_usecase.dart';
import '../../domain/usecases/auth/check_auth_status_usecase.dart';
import '../../domain/usecases/employee/get_employees_usecase.dart';
import '../../domain/usecases/employee/create_employee_usecase.dart';
import '../../domain/usecases/employee/update_employee_usecase.dart';
import '../../domain/usecases/attendance/check_in_usecase.dart';
import '../../domain/usecases/attendance/check_out_usecase.dart';
import '../../domain/usecases/attendance/get_attendance_usecase.dart';
import '../../domain/usecases/leave/apply_leave_usecase.dart';
import '../../domain/usecases/leave/approve_leave_usecase.dart';
import '../../domain/usecases/leave/get_leaves_usecase.dart';
import '../../domain/usecases/project/create_project_usecase.dart';
import '../../domain/usecases/project/get_projects_usecase.dart';
import '../../domain/usecases/task/create_task_usecase.dart';
import '../../domain/usecases/task/update_task_usecase.dart';
import '../../domain/usecases/task/get_tasks_usecase.dart';

// Presentation - BLoCs
import '../../presentation/blocs/auth/auth_bloc.dart';
import '../../presentation/blocs/employee/employee_bloc.dart';
import '../../presentation/blocs/attendance/attendance_bloc.dart';
import '../../presentation/blocs/leave/leave_bloc.dart';
import '../../presentation/blocs/project/project_bloc.dart';
import '../../presentation/blocs/task/task_bloc.dart';
import '../../presentation/blocs/notification/notification_bloc.dart';

// Core Services
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../services/firebase_auth_service.dart';
import '../services/firestore_service.dart';
import '../services/firebase_storage_service.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  final dio = Dio();
  dio.options.baseUrl = 'https://api.workbuddy.com'; // Replace with actual API URL
  dio.options.connectTimeout = const Duration(seconds: 30);
  dio.options.receiveTimeout = const Duration(seconds: 30);
  sl.registerLazySingleton(() => dio);

  // Core services
  sl.registerLazySingleton<StorageService>(() => StorageService());
  sl.registerLazySingleton<NotificationService>(() => NotificationService());
  
  // Firebase services
  sl.registerLazySingleton<FirebaseAuthService>(() => FirebaseAuthService());
  sl.registerLazySingleton<FirestoreService>(() => FirestoreService());
  sl.registerLazySingleton<FirebaseStorageService>(() => FirebaseStorageService());

  // Data sources
  _registerDataSources();
  
  // Repositories
  _registerRepositories();
  
  // Use cases
  _registerUseCases();
  
  // BLoCs
  _registerBlocs();
}

void _registerDataSources() {
  // Local data sources
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<EmployeeLocalDataSource>(
    () => EmployeeLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<AttendanceLocalDataSource>(
    () => AttendanceLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<LeaveLocalDataSource>(
    () => LeaveLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<ProjectLocalDataSource>(
    () => ProjectLocalDataSourceImpl(),
  );
  sl.registerLazySingleton<TaskLocalDataSource>(
    () => TaskLocalDataSourceImpl(),
  );

  // Remote data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<FirebaseAuthService>()),
  );
  sl.registerLazySingleton<EmployeeRemoteDataSource>(
    () => EmployeeRemoteDataSourceImpl(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<AttendanceRemoteDataSource>(
    () => AttendanceRemoteDataSourceImpl(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<LeaveRemoteDataSource>(
    () => LeaveRemoteDataSourceImpl(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<ProjectRemoteDataSource>(
    () => ProjectRemoteDataSourceImpl(sl<FirestoreService>()),
  );
  sl.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSourceImpl(sl<FirestoreService>()),
  );
}

void _registerRepositories() {
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<EmployeeRepository>(
    () => EmployeeRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<AttendanceRepository>(
    () => AttendanceRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<LeaveRepository>(
    () => LeaveRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
    ),
  );
}

void _registerUseCases() {
  // Auth use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => CheckAuthStatusUseCase(sl()));

  // Employee use cases
  sl.registerLazySingleton(() => GetEmployeesUseCase(sl()));
  sl.registerLazySingleton(() => CreateEmployeeUseCase(sl()));
  sl.registerLazySingleton(() => UpdateEmployeeUseCase(sl()));

  // Attendance use cases
  sl.registerLazySingleton(() => CheckInUseCase(sl()));
  sl.registerLazySingleton(() => CheckOutUseCase(sl()));
  sl.registerLazySingleton(() => GetAttendanceUseCase(sl()));

  // Leave use cases
  sl.registerLazySingleton(() => ApplyLeaveUseCase(sl()));
  sl.registerLazySingleton(() => ApproveLeaveUseCase(sl()));
  sl.registerLazySingleton(() => GetLeavesUseCase(sl()));

  // Project use cases
  sl.registerLazySingleton(() => CreateProjectUseCase(sl()));
  sl.registerLazySingleton(() => GetProjectsUseCase(sl()));

  // Task use cases
  sl.registerLazySingleton(() => CreateTaskUseCase(sl()));
  sl.registerLazySingleton(() => UpdateTaskUseCase(sl()));
  sl.registerLazySingleton(() => GetTasksUseCase(sl()));
}

void _registerBlocs() {
  sl.registerFactory(() => AuthBloc(
    loginUseCase: sl(),
    logoutUseCase: sl(),
    checkAuthStatusUseCase: sl(),
  ));
  
  sl.registerFactory(() => EmployeeBloc(
    getEmployees: sl(),
    createEmployee: sl(),
    updateEmployee: sl(),
  ));
  
  sl.registerFactory(() => AttendanceBloc(
    checkIn: sl(),
    checkOut: sl(),
    getAttendance: sl(),
  ));
  
  sl.registerFactory(() => LeaveBloc(
    applyLeave: sl(),
    approveLeave: sl(),
    getLeaves: sl(),
  ));
  
  sl.registerFactory(() => ProjectBloc(
    createProject: sl(),
    getProjects: sl(),
  ));
  
  sl.registerFactory(() => TaskBloc(
    createTask: sl(),
    updateTask: sl(),
    getTasks: sl(),
  ));
  
  sl.registerFactory(() => NotificationBloc());
}
