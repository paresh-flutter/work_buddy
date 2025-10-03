import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../../core/services/firestore_service.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskModel>> getAllTasks();
  Future<List<TaskModel>> getTasksByProjectId(String projectId);
  Future<List<TaskModel>> getTasksByUserId(String userId);
  Future<TaskModel> getTaskById(String id);
  Future<TaskModel> createTask(TaskModel task);
  Future<TaskModel> updateTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<List<TaskModel>> getTasksByStatus(String status);
  Future<List<TaskModel>> getTasksByPriority(String priority);
}

class TaskRemoteDataSourceFirebase implements TaskRemoteDataSource {
  final FirestoreService _firestoreService;
  static const String _collection = 'tasks';

  TaskRemoteDataSourceFirebase(this._firestoreService);

  @override
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final docs = await _firestoreService.getCollection(collection: _collection);
      return docs.map((doc) => TaskModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get tasks: ${e.toString()}');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByProjectId(String projectId) async {
    try {
      return await _firestoreService.getTasksForProject(projectId: projectId)
          .then((docs) => docs.map((doc) => TaskModel.fromJson(doc)).toList());
    } catch (e) {
      throw Exception('Failed to get tasks by project: ${e.toString()}');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByUserId(String userId) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'assigneeId', userId);
      final orderedQuery = _firestoreService.orderBy(query, 'createdAt', descending: true);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: orderedQuery,
      );
      return docs.map((doc) => TaskModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get tasks by user: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: id,
      );

      if (doc == null) {
        throw Exception('Task not found');
      }

      return TaskModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to get task: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    try {
      final data = task.toJson();
      data.remove('id'); // Remove ID to let Firestore generate it
      data['createdAt'] = Timestamp.fromDate(task.createdAt);
      
      data['updatedAt'] = Timestamp.fromDate(task.updatedAt);
      
      if (task.dueDate != null) {
        data['dueDate'] = Timestamp.fromDate(task.dueDate!);
      }

      final docId = await _firestoreService.createDocument(
        collection: _collection,
        data: data,
      );

      return task.copyWith(id: docId);
    } catch (e) {
      throw Exception('Failed to create task: ${e.toString()}');
    }
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    try {
      final data = task.toJson();
      data.remove('id'); // Remove ID from update data
      data['createdAt'] = Timestamp.fromDate(task.createdAt);
      data['updatedAt'] = Timestamp.fromDate(DateTime.now());
      
      if (task.dueDate != null) {
        data['dueDate'] = Timestamp.fromDate(task.dueDate!);
      }

      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: task.id,
        data: data,
      );

      return task.copyWith(updatedAt: DateTime.now());
    } catch (e) {
      throw Exception('Failed to update task: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    try {
      await _firestoreService.deleteDocument(
        collection: _collection,
        documentId: id,
      );
    } catch (e) {
      throw Exception('Failed to delete task: ${e.toString()}');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByStatus(String status) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'status', status);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );
      return docs.map((doc) => TaskModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get tasks by status: ${e.toString()}');
    }
  }

  @override
  Future<List<TaskModel>> getTasksByPriority(String priority) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'priority', priority);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );
      return docs.map((doc) => TaskModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get tasks by priority: ${e.toString()}');
    }
  }
}
