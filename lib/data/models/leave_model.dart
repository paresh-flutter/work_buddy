import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/leave.dart';

part 'leave_model.g.dart';

@HiveType(typeId: 2)
@JsonSerializable()
class LeaveModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String userId;

  @HiveField(2)
  final String leaveType; // sick, casual, paid, unpaid, compensatory

  @HiveField(3)
  final DateTime startDate;

  @HiveField(4)
  final DateTime endDate;

  @HiveField(5)
  final int totalDays;

  @HiveField(6)
  final String reason;

  @HiveField(7)
  final String status; // pending, approved, rejected, cancelled

  @HiveField(8)
  final String? approvedBy;

  @HiveField(9)
  final DateTime? approvedAt;

  @HiveField(10)
  final String? rejectionReason;

  @HiveField(11)
  final List<String>? attachments;

  @HiveField(12)
  final bool isHalfDay;

  @HiveField(13)
  final String? halfDayPeriod; // morning, afternoon

  @HiveField(14)
  final DateTime createdAt;

  @HiveField(15)
  final DateTime updatedAt;

  const LeaveModel({
    required this.id,
    required this.userId,
    required this.leaveType,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.reason,
    required this.status,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
    this.attachments,
    this.isHalfDay = false,
    this.halfDayPeriod,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';

  bool get isActive {
    final now = DateTime.now();
    return isApproved && 
           now.isAfter(startDate.subtract(const Duration(days: 1))) && 
           now.isBefore(endDate.add(const Duration(days: 1)));
  }

  bool get isUpcoming {
    final now = DateTime.now();
    return isApproved && startDate.isAfter(now);
  }

  bool get isPast {
    final now = DateTime.now();
    return endDate.isBefore(now);
  }

  factory LeaveModel.fromJson(Map<String, dynamic> json) =>
      _$LeaveModelFromJson(json);

  Map<String, dynamic> toJson() => _$LeaveModelToJson(this);

  LeaveModel copyWith({
    String? id,
    String? userId,
    String? leaveType,
    DateTime? startDate,
    DateTime? endDate,
    int? totalDays,
    String? reason,
    String? status,
    String? approvedBy,
    DateTime? approvedAt,
    String? rejectionReason,
    List<String>? attachments,
    bool? isHalfDay,
    String? halfDayPeriod,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LeaveModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      leaveType: leaveType ?? this.leaveType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalDays: totalDays ?? this.totalDays,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approvedBy: approvedBy ?? this.approvedBy,
      approvedAt: approvedAt ?? this.approvedAt,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      attachments: attachments ?? this.attachments,
      isHalfDay: isHalfDay ?? this.isHalfDay,
      halfDayPeriod: halfDayPeriod ?? this.halfDayPeriod,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Conversion methods
  Leave toEntity() {
    return Leave(
      id: id,
      userId: userId,
      leaveType: leaveType,
      startDate: startDate,
      endDate: endDate,
      totalDays: totalDays,
      reason: reason,
      status: status,
      approvedBy: approvedBy,
      approvedAt: approvedAt,
      rejectionReason: rejectionReason,
      attachments: attachments,
      isHalfDay: isHalfDay,
      halfDayPeriod: halfDayPeriod,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory LeaveModel.fromEntity(Leave entity) {
    return LeaveModel(
      id: entity.id,
      userId: entity.userId,
      leaveType: entity.leaveType,
      startDate: entity.startDate,
      endDate: entity.endDate,
      totalDays: entity.totalDays,
      reason: entity.reason,
      status: entity.status,
      approvedBy: entity.approvedBy,
      approvedAt: entity.approvedAt,
      rejectionReason: entity.rejectionReason,
      attachments: entity.attachments,
      isHalfDay: entity.isHalfDay,
      halfDayPeriod: entity.halfDayPeriod,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        leaveType,
        startDate,
        endDate,
        totalDays,
        reason,
        status,
        approvedBy,
        approvedAt,
        rejectionReason,
        attachments,
        isHalfDay,
        halfDayPeriod,
        createdAt,
        updatedAt,
      ];
}
