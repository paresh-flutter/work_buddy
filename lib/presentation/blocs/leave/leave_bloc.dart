import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/leave.dart';
import '../../../domain/usecases/leave/apply_leave_usecase.dart';
import '../../../domain/usecases/leave/approve_leave_usecase.dart';
import '../../../domain/usecases/leave/get_leaves_usecase.dart';

part 'leave_event.dart';
part 'leave_state.dart';

class LeaveBloc extends Bloc<LeaveEvent, LeaveState> {
  final ApplyLeaveUseCase applyLeave;
  final ApproveLeaveUseCase approveLeave;
  final GetLeavesUseCase getLeaves;

  LeaveBloc({
    required this.applyLeave,
    required this.approveLeave,
    required this.getLeaves,
  }) : super(LeaveInitial()) {
    on<ApplyLeaveEvent>(_onApplyLeave);
    on<ApproveLeaveEvent>(_onApproveLeave);
    on<GetLeavesEvent>(_onGetLeaves);
  }

  Future<void> _onApplyLeave(
    ApplyLeaveEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());
    
    final result = await applyLeave(event.leave);
    
    result.fold(
      (failure) => emit(LeaveError(failure.message)),
      (leave) => emit(LeaveApplied(leave)),
    );
  }

  Future<void> _onApproveLeave(
    ApproveLeaveEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());
    
    final result = await approveLeave(ApproveLeaveParams(
      leaveId: event.leaveId,
      approverId: event.approverId,
    ));
    
    result.fold(
      (failure) => emit(LeaveError(failure.message)),
      (leave) => emit(LeaveApproved(leave)),
    );
  }

  Future<void> _onGetLeaves(
    GetLeavesEvent event,
    Emitter<LeaveState> emit,
  ) async {
    emit(LeaveLoading());
    
    final result = await getLeaves(event.employeeId);
    
    result.fold(
      (failure) => emit(LeaveError(failure.message)),
      (leaves) => emit(LeaveLoaded(leaves)),
    );
  }
}
