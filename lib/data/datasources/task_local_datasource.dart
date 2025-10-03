import '../models/task_model.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskModel>> getCachedTasks({String? projectId, String? assigneeId});
  Future<TaskModel?> getCachedTask(String id);
  Future<void> cacheTasks(List<TaskModel> tasks);
  Future<void> cacheTask(TaskModel task);
  Future<void> clearTaskCache();
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  @override
  Future<List<TaskModel>> getCachedTasks({String? projectId, String? assigneeId}) async {
    // TODO: Implement Hive cache retrieval with filtering
    throw UnimplementedError();
  }

  @override
  Future<TaskModel?> getCachedTask(String id) async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<void> cacheTasks(List<TaskModel> tasks) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> cacheTask(TaskModel task) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> clearTaskCache() async {
    // TODO: Implement Hive cache clearing
    throw UnimplementedError();
  }
}
