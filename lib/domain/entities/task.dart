import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final String id;
  final String title;
  final String description;
  final String status; // 'todo', 'in_progress', 'review', 'done'
  final String priority; // 'low', 'medium', 'high'
  final String? projectId;
  final String assigneeId;
  final String createdById;
  final DateTime? dueDate;
  final DateTime? startDate;
  final DateTime? completedDate;
  final List<String>? dependencies;
  final List<String>? subtasks;
  final List<String> attachments;
  final List<String> tags;
  final double estimatedHours;
  final double? actualHours;
  final bool isRecurring;
  final String? recurringPattern;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.projectId,
    required this.assigneeId,
    required this.createdById,
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.startDate,
    this.completedDate,
    this.dependencies,
    this.subtasks,
    this.attachments = const [],
    this.tags = const [],
    this.estimatedHours = 0.0,
    this.actualHours,
    this.isRecurring = false,
    this.recurringPattern,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    String? priority,
    String? projectId,
    String? assigneeId,
    String? createdById,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? startDate,
    DateTime? completedDate,
    List<String>? dependencies,
    List<String>? subtasks,
    List<String>? attachments,
    List<String>? tags,
    double? estimatedHours,
    double? actualHours,
    bool? isRecurring,
    String? recurringPattern,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      projectId: projectId ?? this.projectId,
      assigneeId: assigneeId ?? this.assigneeId,
      createdById: createdById ?? this.createdById,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      startDate: startDate ?? this.startDate,
      completedDate: completedDate ?? this.completedDate,
      dependencies: dependencies ?? this.dependencies,
      subtasks: subtasks ?? this.subtasks,
      attachments: attachments ?? this.attachments,
      tags: tags ?? this.tags,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringPattern: recurringPattern ?? this.recurringPattern,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        status,
        priority,
        projectId,
        assigneeId,
        createdById,
        dueDate,
        createdAt,
        updatedAt,
        startDate,
        completedDate,
        dependencies,
        subtasks,
        attachments,
        tags,
        estimatedHours,
        actualHours,
        isRecurring,
        recurringPattern,
      ];
}
