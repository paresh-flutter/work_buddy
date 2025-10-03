import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/task.dart' as task_entity;

part 'task_model.g.dart';

@HiveType(typeId: 4)
@JsonSerializable()
class TaskModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String status; // todo, in_progress, review, done

  @HiveField(4)
  final String priority; // low, medium, high, critical

  @HiveField(5)
  final String projectId;

  @HiveField(6)
  final String assigneeId;

  @HiveField(7)
  final String createdById;

  @HiveField(8)
  final DateTime? dueDate;

  @HiveField(9)
  final DateTime? startDate;

  @HiveField(10)
  final DateTime? completedDate;

  @HiveField(11)
  final List<String>? dependencies; // Task IDs that must be completed first

  @HiveField(12)
  final List<String>? subtasks;

  @HiveField(13)
  final List<String>? attachments;

  @HiveField(14)
  final List<String>? tags;

  @HiveField(15)
  final double estimatedHours;

  @HiveField(16)
  final double? actualHours;

  @HiveField(17)
  final List<TaskComment>? comments;

  @HiveField(18)
  final bool isRecurring;

  @HiveField(19)
  final String? recurringPattern; // daily, weekly, monthly

  @HiveField(20)
  final DateTime createdAt;

  @HiveField(21)
  final DateTime updatedAt;

  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    required this.projectId,
    required this.assigneeId,
    required this.createdById,
    this.dueDate,
    this.startDate,
    this.completedDate,
    this.dependencies,
    this.subtasks,
    this.attachments,
    this.tags,
    this.estimatedHours = 0.0,
    this.actualHours,
    this.comments,
    this.isRecurring = false,
    this.recurringPattern,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isTodo => status == 'todo';
  bool get isInProgress => status == 'in_progress';
  bool get isInReview => status == 'review';
  bool get isDone => status == 'done';

  bool get isOverdue {
    if (dueDate == null || isDone) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDue = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return today == taskDue;
  }

  bool get isDueTomorrow {
    if (dueDate == null) return false;
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final taskDue = DateTime(dueDate!.year, dueDate!.month, dueDate!.day);
    return tomorrow == taskDue;
  }

  Duration? get timeRemaining {
    if (dueDate == null || isDone) return null;
    final now = DateTime.now();
    if (now.isAfter(dueDate!)) return Duration.zero;
    return dueDate!.difference(now);
  }

  double get progressPercentage {
    if (isDone) return 100.0;
    if (isInReview) return 90.0;
    if (isInProgress) return 50.0;
    return 0.0;
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  Map<String, dynamic> toJson() => _$TaskModelToJson(this);

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? status,
    String? priority,
    String? projectId,
    String? assigneeId,
    String? createdById,
    DateTime? dueDate,
    DateTime? startDate,
    DateTime? completedDate,
    List<String>? dependencies,
    List<String>? subtasks,
    List<String>? attachments,
    List<String>? tags,
    double? estimatedHours,
    double? actualHours,
    List<TaskComment>? comments,
    bool? isRecurring,
    String? recurringPattern,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      projectId: projectId ?? this.projectId,
      assigneeId: assigneeId ?? this.assigneeId,
      createdById: createdById ?? this.createdById,
      dueDate: dueDate ?? this.dueDate,
      startDate: startDate ?? this.startDate,
      completedDate: completedDate ?? this.completedDate,
      dependencies: dependencies ?? this.dependencies,
      subtasks: subtasks ?? this.subtasks,
      attachments: attachments ?? this.attachments,
      tags: tags ?? this.tags,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      comments: comments ?? this.comments,
      isRecurring: isRecurring ?? this.isRecurring,
      recurringPattern: recurringPattern ?? this.recurringPattern,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Conversion methods
  task_entity.Task toEntity() {
    return task_entity.Task(
      id: id,
      title: title,
      description: description,
      status: status,
      priority: priority,
      projectId: projectId,
      assigneeId: assigneeId,
      createdById: createdById,
      dueDate: dueDate,
      startDate: startDate,
      completedDate: completedDate,
      dependencies: dependencies,
      subtasks: subtasks,
      attachments: attachments ?? [],
      tags: tags ?? [],
      estimatedHours: estimatedHours,
      actualHours: actualHours,
      isRecurring: isRecurring,
      recurringPattern: recurringPattern,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory TaskModel.fromEntity(task_entity.Task entity) {
    return TaskModel(
      id: entity.id,
      title: entity.title,
      description: entity.description,
      status: entity.status,
      priority: entity.priority,
      projectId: entity.projectId ?? '',
      assigneeId: entity.assigneeId,
      createdById: entity.createdById,
      dueDate: entity.dueDate,
      startDate: entity.startDate,
      completedDate: entity.completedDate,
      dependencies: entity.dependencies,
      subtasks: entity.subtasks,
      attachments: entity.attachments,
      tags: entity.tags,
      estimatedHours: entity.estimatedHours,
      actualHours: entity.actualHours,
      isRecurring: entity.isRecurring,
      recurringPattern: entity.recurringPattern,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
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
        startDate,
        completedDate,
        dependencies,
        subtasks,
        attachments,
        tags,
        estimatedHours,
        actualHours,
        comments,
        isRecurring,
        recurringPattern,
        createdAt,
        updatedAt,
      ];
}

@HiveType(typeId: 5)
@JsonSerializable()
class TaskComment extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String taskId;

  @HiveField(2)
  final String userId;

  @HiveField(3)
  final String comment;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final List<String>? mentions;

  const TaskComment({
    required this.id,
    required this.taskId,
    required this.userId,
    required this.comment,
    required this.createdAt,
    this.mentions,
  });

  factory TaskComment.fromJson(Map<String, dynamic> json) =>
      _$TaskCommentFromJson(json);

  Map<String, dynamic> toJson() => _$TaskCommentToJson(this);

  @override
  List<Object?> get props => [id, taskId, userId, comment, createdAt, mentions];
}
