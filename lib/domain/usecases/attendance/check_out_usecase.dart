import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/attendance.dart';
import '../../repositories/attendance_repository.dart';

class CheckOutParams {
  final String attendanceId;
  final DateTime checkOutTime;

  CheckOutParams({required this.attendanceId, required this.checkOutTime});
}

class CheckOutUseCase implements UseCase<Attendance, CheckOutParams> {
  final AttendanceRepository repository;

  CheckOutUseCase(this.repository);

  @override
  Future<Either<Failure, Attendance>> call(CheckOutParams params) async {
    return await repository.checkOut(params.attendanceId, params.checkOutTime);
  }
}
