import 'package:dartz/dartz.dart';
import '../entities/leave.dart';
import '../../core/error/failures.dart';

abstract class LeaveRepository {
  Future<Either<Failure, Leave>> applyLeave(Leave leave);
  Future<Either<Failure, Leave>> approveLeave(String leaveId, String approverId);
  Future<Either<Failure, Leave>> rejectLeave(String leaveId, String approverId, String reason);
  Future<Either<Failure, List<Leave>>> getLeaves(String employeeId);
  Future<Either<Failure, List<Leave>>> getPendingLeaves();
}
