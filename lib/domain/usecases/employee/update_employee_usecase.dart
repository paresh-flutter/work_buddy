import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/employee.dart';
import '../../repositories/employee_repository.dart';

class UpdateEmployeeUseCase implements UseCase<Employee, Employee> {
  final EmployeeRepository repository;

  UpdateEmployeeUseCase(this.repository);

  @override
  Future<Either<Failure, Employee>> call(Employee params) async {
    return await repository.updateEmployee(params);
  }
}
