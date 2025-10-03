import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/attendance.dart';
import '../../repositories/attendance_repository.dart';

class GetAttendanceParams {
  final String employeeId;
  final DateTime startDate;
  final DateTime endDate;

  GetAttendanceParams({
    required this.employeeId,
    required this.startDate,
    required this.endDate,
  });
}

class GetAttendanceUseCase implements UseCase<List<Attendance>, GetAttendanceParams> {
  final AttendanceRepository repository;

  GetAttendanceUseCase(this.repository);

  @override
  Future<Either<Failure, List<Attendance>>> call(GetAttendanceParams params) async {
    return await repository.getAttendance(
      params.employeeId,
      params.startDate,
      params.endDate,
    );
  }
}
