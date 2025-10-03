import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/attendance.dart';

part 'attendance_model.g.dart';

@HiveType(typeId: 1)
@JsonSerializable()
class AttendanceModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final DateTime date;

  @HiveField(3)
  final DateTime? checkInTime;

  @HiveField(4)
  final DateTime? checkOutTime;

  @HiveField(5)
  final String status; // present, absent, late, half_day

  @HiveField(6)
  final double? workingHours;

  @HiveField(7)
  final double? overtimeHours;

  @HiveField(8)
  final String? notes;

  @HiveField(9)
  final String? location;

  @HiveField(10)
  final bool isManualEntry;

  @HiveField(11)
  final String? approvedBy;

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final DateTime updatedAt;

  const AttendanceModel({
    required this.id,
    required this.userId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.workingHours,
    this.overtimeHours,
    this.notes,
    this.location,
    this.isManualEntry = false,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isCheckedIn => checkInTime != null && checkOutTime == null;
  bool get isCheckedOut => checkInTime != null && checkOutTime != null;
  bool get isPresent => status == 'present';
  bool get isAbsent => status == 'absent';
  bool get isLate => status == 'late';
  bool get isHalfDay => status == 'half_day';

  Duration? get totalWorkTime {
    if (checkInTime != null && checkOutTime != null) {
      return checkOutTime!.difference(checkInTime!);
    }
    return null;
  }

  // Conversion methods
  Attendance toEntity() {
    return Attendance(
      id: id,
      employeeId: userId,
      date: date,
      checkInTime: checkInTime,
      checkOutTime: checkOutTime,
      status: status,
      workingHours: workingHours ?? 0.0,
      overtime: overtimeHours ?? 0.0,
      notes: notes,
      location: location,
      isManualEntry: isManualEntry,
      approvedBy: approvedBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory AttendanceModel.fromEntity(Attendance entity) {
    return AttendanceModel(
      id: entity.id,
      userId: entity.employeeId,
      date: entity.date,
      checkInTime: entity.checkInTime,
      checkOutTime: entity.checkOutTime,
      status: entity.status,
      workingHours: entity.workingHours,
      overtimeHours: entity.overtime,
      notes: entity.notes,
      location: entity.location,
      isManualEntry: entity.isManualEntry,
      approvedBy: entity.approvedBy,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory AttendanceModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceModelFromJson(json);

  Map<String, dynamic> toJson() => _$AttendanceModelToJson(this);

  AttendanceModel copyWith({
    String? id,
    String? userId,
    DateTime? date,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? status,
    double? workingHours,
    double? overtimeHours,
    String? notes,
    String? location,
    bool? isManualEntry,
    String? approvedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AttendanceModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
      workingHours: workingHours ?? this.workingHours,
      overtimeHours: overtimeHours ?? this.overtimeHours,
      notes: notes ?? this.notes,
      location: location ?? this.location,
      isManualEntry: isManualEntry ?? this.isManualEntry,
      approvedBy: approvedBy ?? this.approvedBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        date,
        checkInTime,
        checkOutTime,
        status,
        workingHours,
        overtimeHours,
        notes,
        location,
        isManualEntry,
        approvedBy,
        createdAt,
        updatedAt,
      ];
}
