import 'package:equatable/equatable.dart';

class Leave extends Equatable {
  final String id;
  final String userId;
  final String leaveType; // 'sick', 'casual', 'paid', 'unpaid', 'compensatory'
  final DateTime startDate;
  final DateTime endDate;
  final int totalDays;
  final String reason;
  final String status; // 'pending', 'approved', 'rejected', 'cancelled'
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? rejectionReason;
  final List<String>? attachments;
  final bool isHalfDay;
  final String? halfDayPeriod; // 'morning', 'afternoon'
  final DateTime createdAt;
  final DateTime updatedAt;

  const Leave({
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

  Leave copyWith({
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
    return Leave(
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
