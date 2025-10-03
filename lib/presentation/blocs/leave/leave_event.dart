part of 'leave_bloc.dart';

abstract class LeaveEvent extends Equatable {
  const LeaveEvent();

  @override
  List<Object> get props => [];
}

class ApplyLeaveEvent extends LeaveEvent {
  final Leave leave;

  const ApplyLeaveEvent(this.leave);

  @override
  List<Object> get props => [leave];
}

class ApproveLeaveEvent extends LeaveEvent {
  final String leaveId;
  final String approverId;

  const ApproveLeaveEvent({
    required this.leaveId,
    required this.approverId,
  });

  @override
  List<Object> get props => [leaveId, approverId];
}

class GetLeavesEvent extends LeaveEvent {
  final String employeeId;

  const GetLeavesEvent(this.employeeId);

  @override
  List<Object> get props => [employeeId];
}
