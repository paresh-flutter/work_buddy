import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/leave.dart';
import '../../repositories/leave_repository.dart';

class GetLeavesUseCase implements UseCase<List<Leave>, String> {
  final LeaveRepository repository;

  GetLeavesUseCase(this.repository);

  @override
  Future<Either<Failure, List<Leave>>> call(String employeeId) async {
    return await repository.getLeaves(employeeId);
  }
}
