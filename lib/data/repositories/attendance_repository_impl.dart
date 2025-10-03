import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/attendance.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../datasources/attendance_local_datasource.dart';
import '../datasources/attendance_remote_datasource.dart';

class AttendanceRepositoryImpl implements AttendanceRepository {
  final AttendanceRemoteDataSource remoteDataSource;
  final AttendanceLocalDataSource localDataSource;

  AttendanceRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, Attendance>> checkIn(String employeeId, DateTime checkInTime) async {
    try {
      final attendanceModel = await remoteDataSource.checkIn(employeeId, checkInTime, 'Unknown Location');
      await localDataSource.cacheAttendance(attendanceModel);
      return Right(attendanceModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to check in: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Attendance>> checkOut(String attendanceId, DateTime checkOutTime) async {
    try {
      final attendanceModel = await remoteDataSource.checkOut(attendanceId, checkOutTime, 'Unknown Location');
      await localDataSource.cacheAttendance(attendanceModel);
      return Right(attendanceModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to check out: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Attendance>>> getAttendance(String employeeId, DateTime startDate, DateTime endDate) async {
    try {
      final attendanceModelList = await remoteDataSource.getAttendanceByDateRange(employeeId, startDate, endDate);
      final attendanceList = attendanceModelList.map((model) => model.toEntity()).toList();
      return Right(attendanceList);
    } catch (e) {
      return Left(ServerFailure('Failed to get attendance: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Attendance?>> getTodayAttendance(String employeeId) async {
    try {
      final attendanceModel = await remoteDataSource.getTodayAttendance(employeeId);
      return Right(attendanceModel?.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to get today\'s attendance: ${e.toString()}'));
    }
  }
}
