import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';
import '../../core/services/firestore_service.dart';

abstract class ProjectRemoteDataSource {
  Future<List<ProjectModel>> getAllProjects();
  Future<List<ProjectModel>> getProjectsByUserId(String userId);
  Future<ProjectModel> getProjectById(String id);
  Future<ProjectModel> createProject(ProjectModel project);
  Future<ProjectModel> updateProject(ProjectModel project);
  Future<void> deleteProject(String id);
  Future<List<ProjectModel>> getProjectsByStatus(String status);
  Future<List<ProjectModel>> getProjectsByManager(String managerId);
}

class ProjectRemoteDataSourceFirebase implements ProjectRemoteDataSource {
  final FirestoreService _firestoreService;
  static const String _collection = 'projects';

  ProjectRemoteDataSourceFirebase(this._firestoreService);

  @override
  Future<List<ProjectModel>> getAllProjects() async {
    try {
      final docs = await _firestoreService.getCollection(collection: _collection);
      return docs.map((doc) => ProjectModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get projects: ${e.toString()}');
    }
  }

  @override
  Future<List<ProjectModel>> getProjectsByUserId(String userId) async {
    try {
      return await _firestoreService.getProjectsForUser(userId: userId)
          .then((docs) => docs.map((doc) => ProjectModel.fromJson(doc)).toList());
    } catch (e) {
      throw Exception('Failed to get projects by user: ${e.toString()}');
    }
  }

  @override
  Future<ProjectModel> getProjectById(String id) async {
    try {
      final doc = await _firestoreService.getDocument(
        collection: _collection,
        documentId: id,
      );

      if (doc == null) {
        throw Exception('Project not found');
      }

      return ProjectModel.fromJson(doc);
    } catch (e) {
      throw Exception('Failed to get project: ${e.toString()}');
    }
  }

  @override
  Future<ProjectModel> createProject(ProjectModel project) async {
    try {
      final data = project.toJson();
      data.remove('id'); // Remove ID to let Firestore generate it
      data['startDate'] = Timestamp.fromDate(project.startDate);
      if (project.endDate != null) {
        data['endDate'] = Timestamp.fromDate(project.endDate!);
      }
      data['createdAt'] = Timestamp.fromDate(project.createdAt);
      data['updatedAt'] = Timestamp.fromDate(project.updatedAt);

      final docId = await _firestoreService.createDocument(
        collection: _collection,
        data: data,
      );

      return project.copyWith(id: docId);
    } catch (e) {
      throw Exception('Failed to create project: ${e.toString()}');
    }
  }

  @override
  Future<ProjectModel> updateProject(ProjectModel project) async {
    try {
      final data = project.toJson();
      data.remove('id'); // Remove ID from update data
      data['startDate'] = Timestamp.fromDate(project.startDate);
      if (project.endDate != null) {
        data['endDate'] = Timestamp.fromDate(project.endDate!);
      }
      data['createdAt'] = Timestamp.fromDate(project.createdAt);
      data['updatedAt'] = Timestamp.fromDate(DateTime.now());
      
      await _firestoreService.updateDocument(
        collection: _collection,
        documentId: project.id,
        data: data,
      );

      return project.copyWith(updatedAt: DateTime.now());
    } catch (e) {
      throw Exception('Failed to update project: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteProject(String id) async {
    try {
      await _firestoreService.deleteDocument(
        collection: _collection,
        documentId: id,
      );
    } catch (e) {
      throw Exception('Failed to delete project: ${e.toString()}');
    }
  }

  @override
  Future<List<ProjectModel>> getProjectsByStatus(String status) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'status', status);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );
      return docs.map((doc) => ProjectModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get projects by status: ${e.toString()}');
    }
  }

  @override
  Future<List<ProjectModel>> getProjectsByManager(String managerId) async {
    try {
      final query = _firestoreService.whereEquals(_collection, 'managerId', managerId);
      final docs = await _firestoreService.getCollection(
        collection: _collection,
        query: query,
      );
      return docs.map((doc) => ProjectModel.fromJson(doc)).toList();
    } catch (e) {
      throw Exception('Failed to get projects by manager: ${e.toString()}');
    }
  }
}
