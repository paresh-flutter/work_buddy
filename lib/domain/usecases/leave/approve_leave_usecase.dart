import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/leave.dart';
import '../../repositories/leave_repository.dart';

class ApproveLeaveParams {
  final String leaveId;
  final String approverId;

  ApproveLeaveParams({required this.leaveId, required this.approverId});
}

class ApproveLeaveUseCase implements UseCase<Leave, ApproveLeaveParams> {
  final LeaveRepository repository;

  ApproveLeaveUseCase(this.repository);

  @override
  Future<Either<Failure, Leave>> call(ApproveLeaveParams params) async {
    return await repository.approveLeave(params.leaveId, params.approverId);
  }
}
