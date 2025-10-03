import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/attendance.dart';
import '../../repositories/attendance_repository.dart';

class CheckInParams {
  final String employeeId;
  final DateTime checkInTime;

  CheckInParams({required this.employeeId, required this.checkInTime});
}

class CheckInUseCase implements UseCase<Attendance, CheckInParams> {
  final AttendanceRepository repository;

  CheckInUseCase(this.repository);

  @override
  Future<Either<Failure, Attendance>> call(CheckInParams params) async {
    return await repository.checkIn(params.employeeId, params.checkInTime);
  }
}
