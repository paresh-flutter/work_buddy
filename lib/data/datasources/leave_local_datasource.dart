import '../models/leave_model.dart';

abstract class LeaveLocalDataSource {
  Future<List<LeaveModel>> getCachedLeaves(String employeeId);
  Future<List<LeaveModel>> getCachedPendingLeaves();
  Future<void> cacheLeaves(List<LeaveModel> leaves);
  Future<void> cacheLeave(LeaveModel leave);
  Future<void> clearLeaveCache();
}

class LeaveLocalDataSourceImpl implements LeaveLocalDataSource {
  @override
  Future<List<LeaveModel>> getCachedLeaves(String employeeId) async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<List<LeaveModel>> getCachedPendingLeaves() async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<void> cacheLeaves(List<LeaveModel> leaves) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> cacheLeave(LeaveModel leave) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> clearLeaveCache() async {
    // TODO: Implement Hive cache clearing
    throw UnimplementedError();
  }
}
