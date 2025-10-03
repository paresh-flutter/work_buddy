import 'package:equatable/equatable.dart';

class Attendance extends Equatable {
  final String id;
  final String employeeId;
  final DateTime date;
  final DateTime? checkInTime;
  final DateTime? checkOutTime;
  final String status; // 'present', 'absent', 'late', 'half_day'
  final double workingHours;
  final double overtime;
  final String? notes;
  final String? location;
  final bool isManualEntry;
  final String? approvedBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Attendance({
    required this.id,
    required this.employeeId,
    required this.date,
    this.checkInTime,
    this.checkOutTime,
    required this.status,
    this.workingHours = 0.0,
    this.overtime = 0.0,
    this.notes,
    this.location,
    this.isManualEntry = false,
    this.approvedBy,
    required this.createdAt,
    required this.updatedAt,
  });

  Attendance copyWith({
    String? id,
    String? employeeId,
    DateTime? date,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    String? status,
    double? workingHours,
    double? overtime,
    String? notes,
    String? location,
    bool? isManualEntry,
    String? approvedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Attendance(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      date: date ?? this.date,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      status: status ?? this.status,
      workingHours: workingHours ?? this.workingHours,
      overtime: overtime ?? this.overtime,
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
        employeeId,
        date,
        checkInTime,
        checkOutTime,
        status,
        workingHours,
        overtime,
        notes,
        location,
        isManualEntry,
        approvedBy,
        createdAt,
        updatedAt,
      ];
}
