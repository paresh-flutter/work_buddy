import '../models/employee_model.dart';
import '../../core/services/firestore_service.dart';

abstract class EmployeeRemoteDataSource {
  Future<List<EmployeeModel>> getAllEmployees();
  Future<EmployeeModel> getEmployeeById(String id);
  Future<EmployeeModel> createEmployee(EmployeeModel employee);
  Future<EmployeeModel> updateEmployee(EmployeeModel employee);
  Future<void> deleteEmployee(String id);
  Future<List<EmployeeModel>> getEmployeesByDepartment(String department);
  Future<List<EmployeeModel>> getEmployeesByManager(String managerId);
}

class EmployeeRemoteDataSourceFirebase implements EmployeeRemoteDataSource {
  final FirestoreService _firestoreService;
  static const String _collection = 'employees';

  EmployeeRemoteDataSourceFirebase(this._firestoreService);

  @override
  Future<List<EmployeeModel>> getAllEmployees() async {
    try {
      final docs = await _firestoreService.getCollection(collection: _collection);
      return docs.map((doc) => EmployeeModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get employees: ${e.toString()}');
    }
  }

  @override
  Future<EmployeeModel> getEmployeeById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: id,
      );
      
      if (doc == null) {
        throw Exception('Employee not found');
      }
      
      return EmployeeModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to get employee: ${e.toString()}');
    }
  }

  @override
  Future<EmployeeModel> createEmployee(EmployeeModel employee) async {
    try {
      final data = employee.toJson();
      data.remove('id'); // Remove ID to let Firestore generate it
      
      final docId = await _firestoreService.createDocument(
        collection: _collection,
        data: data,
      );
      
      return employee.copyWith(id: docId);
    } catch (e) {
      throw Exception('Failed to create employee: ${e.toString()}');
    }
  }

  @override
  Future<EmployeeModel> updateEmployee(EmployeeModel employee) async {
    try {
      final data = employee.toJson();
      data.remove('id'); // Remove ID from update data
      
      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: employee.id,
        data: data,
      );
      
      return employee;
    } catch (e) {
      throw Exception('Failed to update employee: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteEmployee(String id) async {
    try {
      await _firestoreService.deleteDocument(
        collection: _collection,
        documentId: id,
      );
    } catch (e) {
      throw Exception('Failed to delete employee: ${e.toString()}');
    }
  }

  @override
  Future<List<EmployeeModel>> getEmployeesByDepartment(String department) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'department', department);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );
      return docs.map((doc) => EmployeeModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get employees by department: ${e.toString()}');
    }
  }

  @override
  Future<List<EmployeeModel>> getEmployeesByManager(String managerId) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'managerId', managerId);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );
      return docs.map((doc) => EmployeeModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get employees by manager: ${e.toString()}');
    }
  }
}
