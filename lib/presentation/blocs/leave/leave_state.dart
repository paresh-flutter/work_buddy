part of 'leave_bloc.dart';

abstract class LeaveState extends Equatable {
  const LeaveState();

  @override
  List<Object> get props => [];
}

class LeaveInitial extends LeaveState {}

class LeaveLoading extends LeaveState {}

class LeaveLoaded extends LeaveState {
  final List<Leave> leaves;

  const LeaveLoaded(this.leaves);

  @override
  List<Object> get props => [leaves];
}

class LeaveApplied extends LeaveState {
  final Leave leave;

  const LeaveApplied(this.leave);

  @override
  List<Object> get props => [leave];
}

class LeaveApproved extends LeaveState {
  final Leave leave;

  const LeaveApproved(this.leave);

  @override
  List<Object> get props => [leave];
}

class LeaveError extends LeaveState {
  final String message;

  const LeaveError(this.message);

  @override
  List<Object> get props => [message];
}
