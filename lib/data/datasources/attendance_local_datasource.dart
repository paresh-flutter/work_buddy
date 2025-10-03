import '../models/attendance_model.dart';

abstract class AttendanceLocalDataSource {
  Future<List<AttendanceModel>> getCachedAttendance(String employeeId);
  Future<AttendanceModel?> getCachedTodayAttendance(String employeeId);
  Future<void> cacheAttendance(AttendanceModel attendance);
  Future<void> cacheAttendanceRecord(AttendanceModel attendance);
  Future<void> clearAttendanceCache();
}

class AttendanceLocalDataSourceImpl implements AttendanceLocalDataSource {
  @override
  Future<List<AttendanceModel>> getCachedAttendance(String employeeId) async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<AttendanceModel?> getCachedTodayAttendance(String employeeId) async {
    // TODO: Implement Hive cache retrieval
    throw UnimplementedError();
  }

  @override
  Future<void> cacheAttendance(AttendanceModel attendance) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> cacheAttendanceRecord(AttendanceModel attendance) async {
    // TODO: Implement Hive cache storage
    throw UnimplementedError();
  }

  @override
  Future<void> clearAttendanceCache() async {
    // TODO: Implement Hive cache clearing
    throw UnimplementedError();
  }
}
