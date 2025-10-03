// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskModelAdapter extends TypeAdapter<TaskModel> {
  @override
  final int typeId = 4;

  @override
  TaskModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskModel(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      status: fields[3] as String,
      priority: fields[4] as String,
      projectId: fields[5] as String,
      assigneeId: fields[6] as String,
      createdById: fields[7] as String,
      dueDate: fields[8] as DateTime?,
      startDate: fields[9] as DateTime?,
      completedDate: fields[10] as DateTime?,
      dependencies: (fields[11] as List?)?.cast<String>(),
      subtasks: (fields[12] as List?)?.cast<String>(),
      attachments: (fields[13] as List?)?.cast<String>(),
      tags: (fields[14] as List?)?.cast<String>(),
      estimatedHours: fields[15] as double,
      actualHours: fields[16] as double?,
      comments: (fields[17] as List?)?.cast<TaskComment>(),
      isRecurring: fields[18] as bool,
      recurringPattern: fields[19] as String?,
      createdAt: fields[20] as DateTime,
      updatedAt: fields[21] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, TaskModel obj) {
    writer
      ..writeByte(22)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.status)
      ..writeByte(4)
      ..write(obj.priority)
      ..writeByte(5)
      ..write(obj.projectId)
      ..writeByte(6)
      ..write(obj.assigneeId)
      ..writeByte(7)
      ..write(obj.createdById)
      ..writeByte(8)
      ..write(obj.dueDate)
      ..writeByte(9)
      ..write(obj.startDate)
      ..writeByte(10)
      ..write(obj.completedDate)
      ..writeByte(11)
      ..write(obj.dependencies)
      ..writeByte(12)
      ..write(obj.subtasks)
      ..writeByte(13)
      ..write(obj.attachments)
      ..writeByte(14)
      ..write(obj.tags)
      ..writeByte(15)
      ..write(obj.estimatedHours)
      ..writeByte(16)
      ..write(obj.actualHours)
      ..writeByte(17)
      ..write(obj.comments)
      ..writeByte(18)
      ..write(obj.isRecurring)
      ..writeByte(19)
      ..write(obj.recurringPattern)
      ..writeByte(20)
      ..write(obj.createdAt)
      ..writeByte(21)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskCommentAdapter extends TypeAdapter<TaskComment> {
  @override
  final int typeId = 5;

  @override
  TaskComment read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TaskComment(
      id: fields[0] as String,
      taskId: fields[1] as String,
      userId: fields[2] as String,
      comment: fields[3] as String,
      createdAt: fields[4] as DateTime,
      mentions: (fields[5] as List?)?.cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, TaskComment obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.taskId)
      ..writeByte(2)
      ..write(obj.userId)
      ..writeByte(3)
      ..write(obj.comment)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.mentions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskCommentAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TaskModel _$TaskModelFromJson(Map<String, dynamic> json) => TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      priority: json['priority'] as String,
      projectId: json['projectId'] as String,
      assigneeId: json['assigneeId'] as String,
      createdById: json['createdById'] as String,
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
      startDate: json['startDate'] == null
          ? null
          : DateTime.parse(json['startDate'] as String),
      completedDate: json['completedDate'] == null
          ? null
          : DateTime.parse(json['completedDate'] as String),
      dependencies: (json['dependencies'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      subtasks: (json['subtasks'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      attachments: (json['attachments'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
      tags: (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList(),
      estimatedHours: (json['estimatedHours'] as num?)?.toDouble() ?? 0.0,
      actualHours: (json['actualHours'] as num?)?.toDouble(),
      comments: (json['comments'] as List<dynamic>?)
          ?.map((e) => TaskComment.fromJson(e as Map<String, dynamic>))
          .toList(),
      isRecurring: json['isRecurring'] as bool? ?? false,
      recurringPattern: json['recurringPattern'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$TaskModelToJson(TaskModel instance) => <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'description': instance.description,
      'status': instance.status,
      'priority': instance.priority,
      'projectId': instance.projectId,
      'assigneeId': instance.assigneeId,
      'createdById': instance.createdById,
      'dueDate': instance.dueDate?.toIso8601String(),
      'startDate': instance.startDate?.toIso8601String(),
      'completedDate': instance.completedDate?.toIso8601String(),
      'dependencies': instance.dependencies,
      'subtasks': instance.subtasks,
      'attachments': instance.attachments,
      'tags': instance.tags,
      'estimatedHours': instance.estimatedHours,
      'actualHours': instance.actualHours,
      'comments': instance.comments,
      'isRecurring': instance.isRecurring,
      'recurringPattern': instance.recurringPattern,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

TaskComment _$TaskCommentFromJson(Map<String, dynamic> json) => TaskComment(
      id: json['id'] as String,
      taskId: json['taskId'] as String,
      userId: json['userId'] as String,
      comment: json['comment'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      mentions: (json['mentions'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$TaskCommentToJson(TaskComment instance) =>
    <String, dynamic>{
      'id': instance.id,
      'taskId': instance.taskId,
      'userId': instance.userId,
      'comment': instance.comment,
      'createdAt': instance.createdAt.toIso8601String(),
      'mentions': instance.mentions,
    };
