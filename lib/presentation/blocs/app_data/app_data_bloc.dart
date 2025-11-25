import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/user.dart';
import '../../../domain/entities/employee.dart';
import '../../../domain/entities/project.dart';
import '../../../domain/entities/task.dart';
import '../../../domain/entities/leave_request.dart';
import '../../../domain/entities/attendance.dart';
import '../../../core/services/data_sync_service.dart';
import '../../../core/utils/role_manager.dart';

// Events
abstract class AppDataEvent extends Equatable {
  const AppDataEvent();

  @override
  List<Object?> get props => [];
}

class AppDataInitialize extends AppDataEvent {
  final User user;
  const AppDataInitialize(this.user);

  @override
  List<Object?> get props => [user];
}

class AppDataRefresh extends AppDataEvent {}

// Employee Events
class CreateEmployeeEvent extends AppDataEvent {
  final Employee employee;
  const CreateEmployeeEvent(this.employee);

  @override
  List<Object?> get props => [employee];
}

class UpdateEmployeeEvent extends AppDataEvent {
  final Employee employee;
  const UpdateEmployeeEvent(this.employee);

  @override
  List<Object?> get props => [employee];
}

class DeleteEmployeeEvent extends AppDataEvent {
  final String employeeId;
  const DeleteEmployeeEvent(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

// Project Events
class CreateProjectEvent extends AppDataEvent {
  final Project project;
  const CreateProjectEvent(this.project);

  @override
  List<Object?> get props => [project];
}

class UpdateProjectEvent extends AppDataEvent {
  final Project project;
  const UpdateProjectEvent(this.project);

  @override
  List<Object?> get props => [project];
}

class DeleteProjectEvent extends AppDataEvent {
  final String projectId;
  const DeleteProjectEvent(this.projectId);

  @override
  List<Object?> get props => [projectId];
}

// Task Events
class CreateTaskEvent extends AppDataEvent {
  final Task task;
  const CreateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class UpdateTaskEvent extends AppDataEvent {
  final Task task;
  const UpdateTaskEvent(this.task);

  @override
  List<Object?> get props => [task];
}

class DeleteTaskEvent extends AppDataEvent {
  final String taskId;
  const DeleteTaskEvent(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

// Leave Events
class CreateLeaveRequestEvent extends AppDataEvent {
  final LeaveRequest leave;
  const CreateLeaveRequestEvent(this.leave);

  @override
  List<Object?> get props => [leave];
}

class UpdateLeaveRequestEvent extends AppDataEvent {
  final LeaveRequest leave;
  const UpdateLeaveRequestEvent(this.leave);

  @override
  List<Object?> get props => [leave];
}

// Attendance Events
class MarkAttendanceEvent extends AppDataEvent {
  final Attendance attendance;
  const MarkAttendanceEvent(this.attendance);

  @override
  List<Object?> get props => [attendance];
}

class UpdateAttendanceEvent extends AppDataEvent {
  final Attendance attendance;
  const UpdateAttendanceEvent(this.attendance);

  @override
  List<Object?> get props => [attendance];
}

// States
abstract class AppDataState extends Equatable {
  const AppDataState();

  @override
  List<Object?> get props => [];
}

class AppDataInitial extends AppDataState {}

class AppDataLoading extends AppDataState {}

class AppDataLoaded extends AppDataState {
  final User currentUser;
  final List<Employee> employees;
  final List<Project> projects;
  final List<Task> tasks;
  final List<LeaveRequest> leaves;
  final List<Attendance> attendance;
  final Map<String, dynamic> analytics;

  const AppDataLoaded({
    required this.currentUser,
    required this.employees,
    required this.projects,
    required this.tasks,
    required this.leaves,
    required this.attendance,
    required this.analytics,
  });

  AppDataLoaded copyWith({
    User? currentUser,
    List<Employee>? employees,
    List<Project>? projects,
    List<Task>? tasks,
    List<LeaveRequest>? leaves,
    List<Attendance>? attendance,
    Map<String, dynamic>? analytics,
  }) {
    return AppDataLoaded(
      currentUser: currentUser ?? this.currentUser,
      employees: employees ?? this.employees,
      projects: projects ?? this.projects,
      tasks: tasks ?? this.tasks,
      leaves: leaves ?? this.leaves,
      attendance: attendance ?? this.attendance,
      analytics: analytics ?? this.analytics,
    );
  }

  // Role-based filtered data
  List<Employee> get filteredEmployees {
    if (RoleManager.hasPermission(currentUser, Permission.viewEmployees)) {
      if (currentUser.role.toLowerCase() == 'admin') {
        return employees;
      } else if (currentUser.role.toLowerCase() == 'manager') {
        // Manager sees their team members
        return employees.where((emp) => 
          emp.managerId == currentUser.id || emp.id == currentUser.id
        ).toList();
      }
    }
    // Staff only sees themselves
    return employees.where((emp) => emp.id == currentUser.id).toList();
  }

  List<Project> get filteredProjects {
    if (RoleManager.hasPermission(currentUser, Permission.viewProjects)) {
      if (currentUser.role.toLowerCase() == 'admin') {
        return projects;
      } else if (currentUser.role.toLowerCase() == 'manager') {
        // Manager sees projects they manage or are part of
        return projects.where((project) => 
          project.managerId == currentUser.id || 
          project.teamMembers.contains(currentUser.id)
        ).toList();
      }
    }
    // Staff sees projects they're part of
    return projects.where((project) => 
      project.teamMembers.contains(currentUser.id)
    ).toList();
  }

  List<Task> get filteredTasks {
    if (RoleManager.hasPermission(currentUser, Permission.viewTasks)) {
      if (currentUser.role.toLowerCase() == 'admin') {
        return tasks;
      } else if (currentUser.role.toLowerCase() == 'manager') {
        // Manager sees tasks in their projects or assigned to their team
        final managerProjects = filteredProjects.map((p) => p.id).toList();
        final teamMembers = filteredEmployees.map((e) => e.id).toList();
        return tasks.where((task) => 
          managerProjects.contains(task.projectId) ||
          teamMembers.contains(task.assigneeId) ||
          task.createdById == currentUser.id
        ).toList();
      }
    }
    // Staff sees tasks assigned to them
    return tasks.where((task) => task.assigneeId == currentUser.id).toList();
  }

  List<LeaveRequest> get filteredLeaves {
    if (RoleManager.hasPermission(currentUser, Permission.viewLeaves)) {
      if (currentUser.role.toLowerCase() == 'admin') {
        return leaves;
      } else if (currentUser.role.toLowerCase() == 'manager') {
        // Manager sees leaves from their team
        final teamMembers = filteredEmployees.map((e) => e.id).toList();
        return leaves.where((leave) => 
          teamMembers.contains(leave.employeeId)
        ).toList();
      }
    }
    // Staff sees only their leaves
    return leaves.where((leave) => leave.employeeId == currentUser.id).toList();
  }

  List<Attendance> get filteredAttendance {
    if (RoleManager.hasPermission(currentUser, Permission.viewAttendance)) {
      if (currentUser.role.toLowerCase() == 'admin') {
        return attendance;
      } else if (currentUser.role.toLowerCase() == 'manager') {
        // Manager sees attendance of their team
        final teamMembers = filteredEmployees.map((e) => e.id).toList();
        return attendance.where((att) => 
          teamMembers.contains(att.employeeId)
        ).toList();
      }
    }
    // Staff sees only their attendance
    return attendance.where((att) => att.employeeId == currentUser.id).toList();
  }

  @override
  List<Object?> get props => [
    currentUser,
    employees,
    projects,
    tasks,
    leaves,
    attendance,
    analytics,
  ];
}

class AppDataError extends AppDataState {
  final String message;
  const AppDataError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class AppDataBloc extends Bloc<AppDataEvent, AppDataState> {
  final DataSyncService _dataSyncService;
  late StreamSubscription _employeesSubscription;
  late StreamSubscription _projectsSubscription;
  late StreamSubscription _tasksSubscription;
  late StreamSubscription _leavesSubscription;
  late StreamSubscription _attendanceSubscription;

  User? _currentUser;
  List<Employee> _employees = [];
  List<Project> _projects = [];
  List<Task> _tasks = [];
  List<LeaveRequest> _leaves = [];
  List<Attendance> _attendance = [];
  Map<String, dynamic> _analytics = {};

  AppDataBloc(this._dataSyncService) : super(AppDataInitial()) {
    on<AppDataInitialize>(_onInitialize);
    on<AppDataRefresh>(_onRefresh);
    on<CreateEmployeeEvent>(_onCreateEmployee);
    on<UpdateEmployeeEvent>(_onUpdateEmployee);
    on<DeleteEmployeeEvent>(_onDeleteEmployee);
    on<CreateProjectEvent>(_onCreateProject);
    on<UpdateProjectEvent>(_onUpdateProject);
    on<DeleteProjectEvent>(_onDeleteProject);
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<CreateLeaveRequestEvent>(_onCreateLeaveRequest);
    on<UpdateLeaveRequestEvent>(_onUpdateLeaveRequest);
    on<MarkAttendanceEvent>(_onMarkAttendance);
    on<UpdateAttendanceEvent>(_onUpdateAttendance);
  }

  Future<void> _onInitialize(AppDataInitialize event, Emitter<AppDataState> emit) async {
    try {
      emit(AppDataLoading());
      
      _currentUser = event.user;
      _dataSyncService.initialize();
      
      // Set up real-time listeners
      _employeesSubscription = _dataSyncService.employeesStream.listen((employees) {
        _employees = employees;
        _emitLoadedState(emit);
      });
      
      _projectsSubscription = _dataSyncService.projectsStream.listen((projects) {
        _projects = projects;
        _emitLoadedState(emit);
      });
      
      _tasksSubscription = _dataSyncService.tasksStream.listen((tasks) {
        _tasks = tasks;
        _emitLoadedState(emit);
      });
      
      _leavesSubscription = _dataSyncService.leavesStream.listen((leaves) {
        _leaves = leaves;
        _emitLoadedState(emit);
      });
      
      _attendanceSubscription = _dataSyncService.attendanceStream.listen((attendance) {
        _attendance = attendance;
        _emitLoadedState(emit);
      });

      // Load analytics data
      await _loadAnalytics();
      
    } catch (e) {
      emit(AppDataError('Failed to initialize app data: $e'));
    }
  }

  Future<void> _onRefresh(AppDataRefresh event, Emitter<AppDataState> emit) async {
    if (_currentUser != null) {
      await _loadAnalytics();
      _emitLoadedState(emit);
    }
  }

  Future<void> _loadAnalytics() async {
    if (_currentUser != null) {
      _analytics = await _dataSyncService.getAnalyticsData(
        _currentUser!.id, 
        _currentUser!.role
      );
    }
  }

  void _emitLoadedState(Emitter<AppDataState> emit) {
    if (_currentUser != null) {
      emit(AppDataLoaded(
        currentUser: _currentUser!,
        employees: _employees,
        projects: _projects,
        tasks: _tasks,
        leaves: _leaves,
        attendance: _attendance,
        analytics: _analytics,
      ));
    }
  }

  // Employee operations
  Future<void> _onCreateEmployee(CreateEmployeeEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.createEmployee)) {
        await _dataSyncService.createEmployee(event.employee);
      }
    } catch (e) {
      emit(AppDataError('Failed to create employee: $e'));
    }
  }

  Future<void> _onUpdateEmployee(UpdateEmployeeEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.editEmployee)) {
        await _dataSyncService.updateEmployee(event.employee);
      }
    } catch (e) {
      emit(AppDataError('Failed to update employee: $e'));
    }
  }

  Future<void> _onDeleteEmployee(DeleteEmployeeEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.deleteEmployee)) {
        await _dataSyncService.deleteEmployee(event.employeeId);
      }
    } catch (e) {
      emit(AppDataError('Failed to delete employee: $e'));
    }
  }

  // Project operations
  Future<void> _onCreateProject(CreateProjectEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.createProject)) {
        await _dataSyncService.createProject(event.project);
      }
    } catch (e) {
      emit(AppDataError('Failed to create project: $e'));
    }
  }

  Future<void> _onUpdateProject(UpdateProjectEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.editProject)) {
        await _dataSyncService.updateProject(event.project);
      }
    } catch (e) {
      emit(AppDataError('Failed to update project: $e'));
    }
  }

  Future<void> _onDeleteProject(DeleteProjectEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.deleteProject)) {
        await _dataSyncService.deleteProject(event.projectId);
      }
    } catch (e) {
      emit(AppDataError('Failed to delete project: $e'));
    }
  }

  // Task operations
  Future<void> _onCreateTask(CreateTaskEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.createTask)) {
        await _dataSyncService.createTask(event.task);
      }
    } catch (e) {
      emit(AppDataError('Failed to create task: $e'));
    }
  }

  Future<void> _onUpdateTask(UpdateTaskEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.editTask)) {
        await _dataSyncService.updateTask(event.task);
      }
    } catch (e) {
      emit(AppDataError('Failed to update task: $e'));
    }
  }

  Future<void> _onDeleteTask(DeleteTaskEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.deleteTask)) {
        await _dataSyncService.deleteTask(event.taskId);
      }
    } catch (e) {
      emit(AppDataError('Failed to delete task: $e'));
    }
  }

  // Leave operations
  Future<void> _onCreateLeaveRequest(CreateLeaveRequestEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.applyLeave)) {
        await _dataSyncService.createLeaveRequest(event.leave);
      }
    } catch (e) {
      emit(AppDataError('Failed to create leave request: $e'));
    }
  }

  Future<void> _onUpdateLeaveRequest(UpdateLeaveRequestEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.approveLeave)) {
        await _dataSyncService.updateLeaveRequest(event.leave);
      }
    } catch (e) {
      emit(AppDataError('Failed to update leave request: $e'));
    }
  }

  // Attendance operations
  Future<void> _onMarkAttendance(MarkAttendanceEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.markAttendance)) {
        await _dataSyncService.markAttendance(event.attendance);
      }
    } catch (e) {
      emit(AppDataError('Failed to mark attendance: $e'));
    }
  }

  Future<void> _onUpdateAttendance(UpdateAttendanceEvent event, Emitter<AppDataState> emit) async {
    try {
      if (_currentUser != null && RoleManager.hasPermission(_currentUser!, Permission.editAttendance)) {
        await _dataSyncService.updateAttendance(event.attendance);
      }
    } catch (e) {
      emit(AppDataError('Failed to update attendance: $e'));
    }
  }

  @override
  Future<void> close() {
    _employeesSubscription.cancel();
    _projectsSubscription.cancel();
    _tasksSubscription.cancel();
    _leavesSubscription.cancel();
    _attendanceSubscription.cancel();
    _dataSyncService.dispose();
    return super.close();
  }
}
