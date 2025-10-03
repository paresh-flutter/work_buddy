import 'package:dartz/dartz.dart';
import '../entities/attendance.dart';
import '../../core/error/failures.dart';

abstract class AttendanceRepository {
  Future<Either<Failure, Attendance>> checkIn(String employeeId, DateTime checkInTime);
  Future<Either<Failure, Attendance>> checkOut(String attendanceId, DateTime checkOutTime);
  Future<Either<Failure, List<Attendance>>> getAttendance(String employeeId, DateTime startDate, DateTime endDate);
  Future<Either<Failure, Attendance?>> getTodayAttendance(String employeeId);
}
