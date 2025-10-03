part of 'attendance_bloc.dart';

abstract class AttendanceEvent extends Equatable {
  const AttendanceEvent();

  @override
  List<Object> get props => [];
}

class CheckInEvent extends AttendanceEvent {
  final String employeeId;
  final DateTime checkInTime;

  const CheckInEvent({
    required this.employeeId,
    required this.checkInTime,
  });

  @override
  List<Object> get props => [employeeId, checkInTime];
}

class CheckOutEvent extends AttendanceEvent {
  final String attendanceId;
  final DateTime checkOutTime;

  const CheckOutEvent({
    required this.attendanceId,
    required this.checkOutTime,
  });

  @override
  List<Object> get props => [attendanceId, checkOutTime];
}

class GetAttendanceEvent extends AttendanceEvent {
  final String employeeId;
  final DateTime startDate;
  final DateTime endDate;

  const GetAttendanceEvent({
    required this.employeeId,
    required this.startDate,
    required this.endDate,
  });

  @override
  List<Object> get props => [employeeId, startDate, endDate];
}
