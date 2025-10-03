import '../models/project_model.dart';

abstract class ProjectLocalDataSource {
  Future<List<ProjectModel>> getCachedProjects();
  Future<ProjectModel?> getCachedProject(String id);
  Future<void> cacheProjects(List<ProjectModel> projects);
  Future<void> cacheProject(ProjectModel project);
  Future<void> clearProjectCache();
}

class ProjectLocalDataSourceImpl implements ProjectLocalDataSource {
  @override
  Future<List<ProjectModel>> getCachedProjects() async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<ProjectModel?> getCachedProject(String id) async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<void> cacheProjects(List<ProjectModel> projects) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> cacheProject(ProjectModel project) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> clearProjectCache() async {
    // TODO: Implement Hive cache clearing
    throw UnimplementedError();
  }
}
