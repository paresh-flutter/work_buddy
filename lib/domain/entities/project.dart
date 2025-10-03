import 'package:equatable/equatable.dart';

class Project extends Equatable {
  final String id;
  final String name;
  final String description;
  final String status; // 'active', 'completed', 'on_hold', 'cancelled'
  final String priority; // 'low', 'medium', 'high'
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime? actualEndDate;
  final String managerId;
  final List<String> teamMembers;
  final double progress; // 0.0 to 1.0
  final double? budget;
  final String? clientName;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Project({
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
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  Project copyWith({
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
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Project(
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
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
        createdAt,
        updatedAt,
      ];
}
