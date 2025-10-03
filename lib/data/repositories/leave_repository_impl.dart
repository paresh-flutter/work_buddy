import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/leave.dart';
import '../../domain/repositories/leave_repository.dart';
import '../datasources/leave_local_datasource.dart';
import '../datasources/leave_remote_datasource.dart';
import '../models/leave_model.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final LeaveRemoteDataSource remoteDataSource;
  final LeaveLocalDataSource localDataSource;

  LeaveRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, Leave>> applyLeave(Leave leave) async {
    try {
      final leaveModel = LeaveModel.fromEntity(leave);
      final appliedLeave = await remoteDataSource.createLeave(leaveModel);
      return Right(appliedLeave.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to apply leave: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Leave>> approveLeave(String leaveId, String approverId) async {
    try {
      final approvedLeave = await remoteDataSource.approveLeave(leaveId, approverId);
      return Right(approvedLeave.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to approve leave: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Leave>> rejectLeave(String leaveId, String approverId, String reason) async {
    try {
      final rejectedLeave = await remoteDataSource.rejectLeave(leaveId, approverId, reason);
      return Right(rejectedLeave.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to reject leave: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Leave>>> getLeaves(String employeeId) async {
    try {
      final leaves = await remoteDataSource.getLeavesByUserId(employeeId);
      return Right(leaves.map((leave) => leave.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure('Failed to get leaves: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Leave>>> getPendingLeaves() async {
    try {
      final pendingLeaves = await remoteDataSource.getPendingLeaves();
      return Right(pendingLeaves.map((leave) => leave.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure('Failed to get pending leaves: ${e.toString()}'));
    }
  }
}
