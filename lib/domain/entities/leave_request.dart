import 'package:equatable/equatable.dart';

class LeaveRequest extends Equatable {
  final String id;
  final String employeeId;
  final String type; // 'sick', 'vacation', 'personal', 'emergency'
  final DateTime startDate;
  final DateTime endDate;
  final String reason;
  final String status; // 'pending', 'approved', 'rejected'
  final String? approverId;
  final String? approverComments;
  final bool isHalfDay;
  final List<String> attachments;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const LeaveRequest({
    required this.id,
    required this.employeeId,
    required this.type,
    required this.startDate,
    required this.endDate,
    required this.reason,
    required this.status,
    this.approverId,
    this.approverComments,
    this.isHalfDay = false,
    this.attachments = const [],
    this.createdAt,
    this.updatedAt,
  });

  LeaveRequest copyWith({
    String? id,
    String? employeeId,
    String? type,
    DateTime? startDate,
    DateTime? endDate,
    String? reason,
    String? status,
    String? approverId,
    String? approverComments,
    bool? isHalfDay,
    List<String>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LeaveRequest(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      type: type ?? this.type,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      approverId: approverId ?? this.approverId,
      approverComments: approverComments ?? this.approverComments,
      isHalfDay: isHalfDay ?? this.isHalfDay,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get totalDays {
    final difference = endDate.difference(startDate).inDays + 1;
    return isHalfDay ? (difference / 2).ceil() : difference;
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';

  @override
  List<Object?> get props => [
        id,
        employeeId,
        type,
        startDate,
        endDate,
        reason,
        status,
        approverId,
        approverComments,
        isHalfDay,
        attachments,
        createdAt,
        updatedAt,
      ];
}
