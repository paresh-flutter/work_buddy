import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/employee_repository.dart';
import '../datasources/employee_local_datasource.dart';
import '../datasources/employee_remote_datasource.dart';
import '../models/employee_model.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final EmployeeRemoteDataSource remoteDataSource;
  final EmployeeLocalDataSource localDataSource;

  EmployeeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Employee>>> getEmployees() async {
    try {
      final employeeModels = await remoteDataSource.getEmployees();
      await localDataSource.cacheEmployees(employeeModels);
      final employees = employeeModels.map((model) => model.toEntity()).toList();
      return Right(employees);
    } catch (e) {
      try {
        final cachedEmployeeModels = await localDataSource.getCachedEmployees();
        final employees = cachedEmployeeModels.map((model) => model.toEntity()).toList();
        return Right(employees);
      } catch (cacheError) {
        return Left(ServerFailure('Failed to get employees: ${e.toString()}'));
      }
    }
  }

  @override
  Future<Either<Failure, Employee>> getEmployee(String id) async {
    try {
      final employeeModel = await remoteDataSource.getEmployee(id);
      return Right(employeeModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to get employee: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Employee>> createEmployee(Employee employee) async {
    try {
      final employeeModel = EmployeeModel.fromEntity(employee);
      final createdEmployeeModel = await remoteDataSource.createEmployee(employeeModel);
      return Right(createdEmployeeModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to create employee: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Employee>> updateEmployee(Employee employee) async {
    try {
      final employeeModel = EmployeeModel.fromEntity(employee);
      final updatedEmployeeModel = await remoteDataSource.updateEmployee(employeeModel);
      return Right(updatedEmployeeModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to update employee: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteEmployee(String id) async {
    try {
      await remoteDataSource.deleteEmployee(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to delete employee: ${e.toString()}'));
    }
  }
}
