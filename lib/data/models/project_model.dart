import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/project.dart';

part 'project_model.g.dart';

@HiveType(typeId: 3)
@JsonSerializable()
class ProjectModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String description;

  @HiveField(3)
  final String status; // planning, active, on_hold, completed, cancelled

  @HiveField(4)
  final String priority; // low, medium, high, critical

  @HiveField(5)
  final DateTime startDate;

  @HiveField(6)
  final DateTime? endDate;

  @HiveField(7)
  final DateTime? actualEndDate;

  @HiveField(8)
  final String managerId;

  @HiveField(9)
  final List<String> teamMembers;

  @HiveField(10)
  final double progress; // 0.0 to 1.0

  @HiveField(11)
  final double? budget;

  @HiveField(12)
  final String? clientName;

  @HiveField(13)
  final List<String>? tags;

  @HiveField(14)
  final List<String>? attachments;

  @HiveField(15)
  final DateTime createdAt;

  @HiveField(16)
  final DateTime updatedAt;

  const ProjectModel({
    required this.id,
    required this.name,
    required this.description,
    required this.status,
    required this.priority,
    required this.startDate,
    this.endDate,
    this.actualEndDate,
    required this.managerId,
    required this.teamMembers,
    this.progress = 0.0,
    this.budget,
    this.clientName,
    this.tags,
    this.attachments,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'active';
  bool get isCompleted => status == 'completed';
  bool get isOnHold => status == 'on_hold';
  bool get isCancelled => status == 'cancelled';
  bool get isPlanning => status == 'planning';

  bool get isOverdue {
    if (endDate == null || isCompleted) return false;
    return DateTime.now().isAfter(endDate!);
  }

  bool get isUpcoming {
    return startDate.isAfter(DateTime.now());
  }

  int get progressPercentage => (progress * 100).round();

  Duration? get duration {
    if (endDate == null) return null;
    return endDate!.difference(startDate);
  }

  Duration? get remainingTime {
    if (endDate == null || isCompleted) return null;
    final now = DateTime.now();
    if (now.isAfter(endDate!)) return Duration.zero;
    return endDate!.difference(now);
  }

  factory ProjectModel.fromJson(Map<String, dynamic> json) =>
      _$ProjectModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProjectModelToJson(this);

  ProjectModel copyWith({
    String? id,
    String? name,
    String? description,
    String? status,
    String? priority,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? actualEndDate,
    String? managerId,
    List<String>? teamMembers,
    double? progress,
    double? budget,
    String? clientName,
    List<String>? tags,
    List<String>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProjectModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      actualEndDate: actualEndDate ?? this.actualEndDate,
      managerId: managerId ?? this.managerId,
      teamMembers: teamMembers ?? this.teamMembers,
      progress: progress ?? this.progress,
      budget: budget ?? this.budget,
      clientName: clientName ?? this.clientName,
      tags: tags ?? this.tags,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Conversion methods
  Project toEntity() {
    return Project(
      id: id,
      name: name,
      description: description,
      status: status,
      priority: priority,
      startDate: startDate,
      endDate: endDate,
      actualEndDate: actualEndDate,
      managerId: managerId,
      teamMembers: teamMembers,
      progress: progress,
      budget: budget,
      clientName: clientName,
      tags: tags ?? [],
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory ProjectModel.fromEntity(Project entity) {
    return ProjectModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      status: entity.status,
      priority: entity.priority,
      startDate: entity.startDate,
      endDate: entity.endDate,
      actualEndDate: entity.actualEndDate,
      managerId: entity.managerId,
      teamMembers: entity.teamMembers,
      progress: entity.progress,
      budget: entity.budget,
      clientName: entity.clientName,
      tags: entity.tags,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        status,
        priority,
        startDate,
        endDate,
        actualEndDate,
        managerId,
        teamMembers,
        progress,
        budget,
        clientName,
        tags,
        attachments,
        createdAt,
        updatedAt,
      ];
}
