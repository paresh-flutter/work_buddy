import '../models/employee_model.dart';

abstract class EmployeeLocalDataSource {
  Future<List<EmployeeModel>> getCachedEmployees();
  Future<EmployeeModel?> getCachedEmployee(String id);
  Future<void> cacheEmployees(List<EmployeeModel> employees);
  Future<void> cacheEmployee(EmployeeModel employee);
  Future<void> clearEmployeeCache();
}

class EmployeeLocalDataSourceImpl implements EmployeeLocalDataSource {
  @override
  Future<List<EmployeeModel>> getCachedEmployees() async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<EmployeeModel?> getCachedEmployee(String id) async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<void> cacheEmployees(List<EmployeeModel> employees) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> cacheEmployee(EmployeeModel employee) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> clearEmployeeCache() async {
    // TODO: Implement Hive cache clearing
    throw UnimplementedError();
  }
}
