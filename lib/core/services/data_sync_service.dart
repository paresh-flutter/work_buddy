import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/project.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/leave_request.dart';
import '../../domain/entities/attendance.dart';

class DataSyncService {
  static final DataSyncService _instance = DataSyncService._internal();
  factory DataSyncService() => _instance;
  DataSyncService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Stream controllers for real-time updates
  final StreamController<List<Employee>> _employeesController = StreamController<List<Employee>>.broadcast();
  final StreamController<List<Project>> _projectsController = StreamController<List<Project>>.broadcast();
  final StreamController<List<Task>> _tasksController = StreamController<List<Task>>.broadcast();
  final StreamController<List<LeaveRequest>> _leavesController = StreamController<List<LeaveRequest>>.broadcast();
  final StreamController<List<Attendance>> _attendanceController = StreamController<List<Attendance>>.broadcast();

  // Getters for streams
  Stream<List<Employee>> get employeesStream => _employeesController.stream;
  Stream<List<Project>> get projectsStream => _projectsController.stream;
  Stream<List<Task>> get tasksStream => _tasksController.stream;
  Stream<List<LeaveRequest>> get leavesStream => _leavesController.stream;
  Stream<List<Attendance>> get attendanceStream => _attendanceController.stream;

  // Initialize listeners
  void initialize() {
    _listenToEmployees();
    _listenToProjects();
    _listenToTasks();
    _listenToLeaves();
    _listenToAttendance();
  }

  // Employee Management
  void _listenToEmployees() {
    _firestore.collection('employees').snapshots().listen((snapshot) {
      final employees = snapshot.docs.map((doc) {
        final data = doc.data();
        return Employee(
          id: doc.id,
          name: data['name'] ?? '',
          email: data['email'] ?? '',
          phone: data['phone'] ?? '',
          department: data['department'] ?? '',
          designation: data['designation'] ?? '',
          role: data['role'] ?? 'staff',
          joiningDate: (data['joiningDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          salary: (data['salary'] as num?)?.toDouble() ?? 0.0,
          isActive: data['isActive'] ?? true,
          profileImageUrl: data['profileImageUrl'],
          address: data['address'],
          emergencyContact: data['emergencyContact'],
          skills: List<String>.from(data['skills'] ?? []),
          managerId: data['managerId'],
          createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
        );
      }).toList();
      _employeesController.add(employees);
    });
  }

  Future<void> createEmployee(Employee employee) async {
    await _firestore.collection('employees').doc(employee.id).set({
      'name': employee.name,
      'email': employee.email,
      'phone': employee.phone,
      'department': employee.department,
      'designation': employee.designation,
      'role': employee.role,
      'joiningDate': Timestamp.fromDate(employee.joiningDate),
      'salary': employee.salary,
      'isActive': employee.isActive,
      'profileImageUrl': employee.profileImageUrl,
      'address': employee.address,
      'emergencyContact': employee.emergencyContact,
      'skills': employee.skills,
      'managerId': employee.managerId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateEmployee(Employee employee) async {
    await _firestore.collection('employees').doc(employee.id).update({
      'name': employee.name,
      'email': employee.email,
      'phone': employee.phone,
      'department': employee.department,
      'designation': employee.designation,
      'role': employee.role,
      'salary': employee.salary,
      'isActive': employee.isActive,
      'profileImageUrl': employee.profileImageUrl,
      'address': employee.address,
      'emergencyContact': employee.emergencyContact,
      'skills': employee.skills,
      'managerId': employee.managerId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteEmployee(String employeeId) async {
    await _firestore.collection('employees').doc(employeeId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  // Project Management
  void _listenToProjects() {
    _firestore.collection('projects').snapshots().listen((snapshot) {
      final projects = snapshot.docs.map((doc) {
        final data = doc.data();
        return Project(
          id: doc.id,
          name: data['name'] ?? '',
          description: data['description'] ?? '',
          status: data['status'] ?? 'active',
          priority: data['priority'] ?? 'medium',
          startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          endDate: (data['endDate'] as Timestamp?)?.toDate(),
          managerId: data['managerId'] ?? '',
          teamMembers: List<String>.from(data['teamMembers'] ?? []),
          budget: (data['budget'] as num?)?.toDouble(),
          progress: (data['progress'] as num?)?.toDouble() ?? 0.0,
          actualEndDate: (data['actualEndDate'] as Timestamp?)?.toDate(),
          clientName: data['clientName'],
          tags: List<String>.from(data['tags'] ?? []),
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      _projectsController.add(projects);
    });
  }

  Future<void> createProject(Project project) async {
    await _firestore.collection('projects').doc(project.id).set({
      'name': project.name,
      'description': project.description,
      'status': project.status,
      'priority': project.priority,
      'startDate': Timestamp.fromDate(project.startDate),
      'endDate': project.endDate != null ? Timestamp.fromDate(project.endDate!) : null,
      'managerId': project.managerId,
      'teamMembers': project.teamMembers,
      'budget': project.budget,
      'progress': project.progress,
      'tags': project.tags,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateProject(Project project) async {
    await _firestore.collection('projects').doc(project.id).update({
      'name': project.name,
      'description': project.description,
      'status': project.status,
      'priority': project.priority,
      'startDate': Timestamp.fromDate(project.startDate),
      'endDate': project.endDate != null ? Timestamp.fromDate(project.endDate!) : null,
      'managerId': project.managerId,
      'teamMembers': project.teamMembers,
      'budget': project.budget,
      'progress': project.progress,
      'tags': project.tags,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Task Management
  void _listenToTasks() {
    _firestore.collection('tasks').snapshots().listen((snapshot) {
      final tasks = snapshot.docs.map((doc) {
        final data = doc.data();
        return Task(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          status: data['status'] ?? 'todo',
          priority: data['priority'] ?? 'medium',
          assigneeId: data['assigneeId'] ?? '',
          projectId: data['projectId'],
          createdById: data['createdById'] ?? '',
          dueDate: (data['dueDate'] as Timestamp?)?.toDate(),
          estimatedHours: (data['estimatedHours'] as num?)?.toDouble() ?? 0.0,
          actualHours: (data['actualHours'] as num?)?.toDouble(),
          tags: List<String>.from(data['tags'] ?? []),
          attachments: List<String>.from(data['attachments'] ?? []),
          startDate: (data['startDate'] as Timestamp?)?.toDate(),
          completedDate: (data['completedDate'] as Timestamp?)?.toDate(),
          dependencies: data['dependencies'] != null ? List<String>.from(data['dependencies']) : null,
          subtasks: data['subtasks'] != null ? List<String>.from(data['subtasks']) : null,
          isRecurring: data['isRecurring'] ?? false,
          recurringPattern: data['recurringPattern'],
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      _tasksController.add(tasks);
    });
  }

  Future<void> createTask(Task task) async {
    await _firestore.collection('tasks').doc(task.id).set({
      'title': task.title,
      'description': task.description,
      'status': task.status,
      'priority': task.priority,
      'assigneeId': task.assigneeId,
      'projectId': task.projectId,
      'createdById': task.createdById,
      'dueDate': task.dueDate != null ? Timestamp.fromDate(task.dueDate!) : null,
      'estimatedHours': task.estimatedHours,
      'actualHours': task.actualHours,
      'tags': task.tags,
      'attachments': task.attachments,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTask(Task task) async {
    await _firestore.collection('tasks').doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'status': task.status,
      'priority': task.priority,
      'assigneeId': task.assigneeId,
      'projectId': task.projectId,
      'dueDate': task.dueDate != null ? Timestamp.fromDate(task.dueDate!) : null,
      'estimatedHours': task.estimatedHours,
      'actualHours': task.actualHours,
      'tags': task.tags,
      'attachments': task.attachments,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Leave Management
  void _listenToLeaves() {
    _firestore.collection('leaves').snapshots().listen((snapshot) {
      final leaves = snapshot.docs.map((doc) {
        final data = doc.data();
        return LeaveRequest(
          id: doc.id,
          employeeId: data['employeeId'] ?? '',
          type: data['type'] ?? '',
          startDate: (data['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          endDate: (data['endDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
          reason: data['reason'] ?? '',
          status: data['status'] ?? 'pending',
          approverId: data['approverId'],
          approverComments: data['approverComments'],
          isHalfDay: data['isHalfDay'] ?? false,
          attachments: List<String>.from(data['attachments'] ?? []),
        );
      }).toList();
      _leavesController.add(leaves);
    });
  }

  Future<void> createLeaveRequest(LeaveRequest leave) async {
    await _firestore.collection('leaves').doc(leave.id).set({
      'employeeId': leave.employeeId,
      'type': leave.type,
      'startDate': Timestamp.fromDate(leave.startDate),
      'endDate': Timestamp.fromDate(leave.endDate),
      'reason': leave.reason,
      'status': leave.status,
      'approverId': leave.approverId,
      'approverComments': leave.approverComments,
      'isHalfDay': leave.isHalfDay,
      'attachments': leave.attachments,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateLeaveRequest(LeaveRequest leave) async {
    await _firestore.collection('leaves').doc(leave.id).update({
      'status': leave.status,
      'approverId': leave.approverId,
      'approverComments': leave.approverComments,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Attendance Management
  void _listenToAttendance() {
    _firestore.collection('attendance').snapshots().listen((snapshot) {
      final attendance = snapshot.docs.map((doc) {
        final data = doc.data();
        return Attendance(
          id: doc.id,
          employeeId: data['employeeId'] ?? '',
          date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
          checkInTime: (data['checkInTime'] as Timestamp?)?.toDate(),
          checkOutTime: (data['checkOutTime'] as Timestamp?)?.toDate(),
          status: data['status'] ?? 'absent',
          workingHours: (data['workingHours'] as num?)?.toDouble() ?? 0.0,
          overtime: (data['overtime'] as num?)?.toDouble() ?? 0.0,
          location: data['location'],
          notes: data['notes'],
          isManualEntry: data['isManualEntry'] ?? false,
          approvedBy: data['approvedBy'],
          createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList();
      _attendanceController.add(attendance);
    });
  }

  Future<void> markAttendance(Attendance attendance) async {
    await _firestore.collection('attendance').doc(attendance.id).set({
      'employeeId': attendance.employeeId,
      'date': Timestamp.fromDate(attendance.date),
      'checkInTime': attendance.checkInTime != null ? Timestamp.fromDate(attendance.checkInTime!) : null,
      'checkOutTime': attendance.checkOutTime != null ? Timestamp.fromDate(attendance.checkOutTime!) : null,
      'status': attendance.status,
      'workingHours': attendance.workingHours,
      'overtime': attendance.overtime,
      'location': attendance.location,
      'notes': attendance.notes,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateAttendance(Attendance attendance) async {
    await _firestore.collection('attendance').doc(attendance.id).update({
      'checkOutTime': attendance.checkOutTime != null ? Timestamp.fromDate(attendance.checkOutTime!) : null,
      'status': attendance.status,
      'workingHours': attendance.workingHours,
      'overtime': attendance.overtime,
      'location': attendance.location,
      'notes': attendance.notes,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Analytics and Reports
  Future<Map<String, dynamic>> getAnalyticsData(String userId, String role) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    
    // Get employees count
    final employeesSnapshot = await _firestore.collection('employees')
        .where('isActive', isEqualTo: true)
        .get();
    
    // Get projects count
    final projectsSnapshot = await _firestore.collection('projects')
        .where('status', isEqualTo: 'active')
        .get();
    
    // Get tasks count
    final tasksSnapshot = await _firestore.collection('tasks').get();
    
    // Get leaves count for current month
    final leavesSnapshot = await _firestore.collection('leaves')
        .where('startDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .get();
    
    // Get attendance for current month
    final attendanceSnapshot = await _firestore.collection('attendance')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfMonth))
        .get();

    return {
      'employees': {
        'total': employeesSnapshot.docs.length,
        'active': employeesSnapshot.docs.where((doc) => doc.data()['isActive'] == true).length,
        'byDepartment': _groupByField(employeesSnapshot.docs, 'department'),
        'byRole': _groupByField(employeesSnapshot.docs, 'role'),
      },
      'projects': {
        'total': projectsSnapshot.docs.length,
        'active': projectsSnapshot.docs.where((doc) => doc.data()['status'] == 'active').length,
        'completed': projectsSnapshot.docs.where((doc) => doc.data()['status'] == 'completed').length,
        'byStatus': _groupByField(projectsSnapshot.docs, 'status'),
      },
      'tasks': {
        'total': tasksSnapshot.docs.length,
        'completed': tasksSnapshot.docs.where((doc) => doc.data()['status'] == 'completed').length,
        'inProgress': tasksSnapshot.docs.where((doc) => doc.data()['status'] == 'in_progress').length,
        'pending': tasksSnapshot.docs.where((doc) => doc.data()['status'] == 'todo').length,
        'byStatus': _groupByField(tasksSnapshot.docs, 'status'),
        'byPriority': _groupByField(tasksSnapshot.docs, 'priority'),
      },
      'leaves': {
        'total': leavesSnapshot.docs.length,
        'pending': leavesSnapshot.docs.where((doc) => doc.data()['status'] == 'pending').length,
        'approved': leavesSnapshot.docs.where((doc) => doc.data()['status'] == 'approved').length,
        'rejected': leavesSnapshot.docs.where((doc) => doc.data()['status'] == 'rejected').length,
        'byType': _groupByField(leavesSnapshot.docs, 'type'),
      },
      'attendance': {
        'total': attendanceSnapshot.docs.length,
        'present': attendanceSnapshot.docs.where((doc) => doc.data()['status'] == 'present').length,
        'absent': attendanceSnapshot.docs.where((doc) => doc.data()['status'] == 'absent').length,
        'late': attendanceSnapshot.docs.where((doc) => doc.data()['status'] == 'late').length,
        'averageHours': _calculateAverageHours(attendanceSnapshot.docs),
      },
    };
  }

  Map<String, int> _groupByField(List<QueryDocumentSnapshot> docs, String field) {
    final Map<String, int> result = {};
    for (final doc in docs) {
      final value = doc.data() as Map<String, dynamic>;
      final fieldValue = value[field]?.toString() ?? 'Unknown';
      result[fieldValue] = (result[fieldValue] ?? 0) + 1;
    }
    return result;
  }

  double _calculateAverageHours(List<QueryDocumentSnapshot> docs) {
    if (docs.isEmpty) return 0.0;
    
    double totalHours = 0.0;
    int count = 0;
    
    for (final doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      final hours = (data['workingHours'] as num?)?.toDouble() ?? 0.0;
      if (hours > 0) {
        totalHours += hours;
        count++;
      }
    }
    
    return count > 0 ? totalHours / count : 0.0;
  }

  // Add only the missing delete methods
  Future<void> deleteProject(String projectId) async {
    await _firestore.collection('projects').doc(projectId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteTask(String taskId) async {
    await _firestore.collection('tasks').doc(taskId).update({
      'isActive': false,
      'deletedAt': FieldValue.serverTimestamp(),
    });
  }

  // Cleanup
  void dispose() {
    _employeesController.close();
    _projectsController.close();
    _tasksController.close();
    _leavesController.close();
    _attendanceController.close();
  }
}
