import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/leave.dart';
import '../../repositories/leave_repository.dart';

class ApplyLeaveUseCase implements UseCase<Leave, Leave> {
  final LeaveRepository repository;

  ApplyLeaveUseCase(this.repository);

  @override
  Future<Either<Failure, Leave>> call(Leave params) async {
    return await repository.applyLeave(params);
  }
}
