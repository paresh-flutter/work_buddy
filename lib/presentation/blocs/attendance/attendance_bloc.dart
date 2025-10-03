import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/attendance.dart';
import '../../../domain/usecases/attendance/check_in_usecase.dart';
import '../../../domain/usecases/attendance/check_out_usecase.dart';
import '../../../domain/usecases/attendance/get_attendance_usecase.dart';

part 'attendance_event.dart';
part 'attendance_state.dart';

class AttendanceBloc extends Bloc<AttendanceEvent, AttendanceState> {
  final CheckInUseCase checkIn;
  final CheckOutUseCase checkOut;
  final GetAttendanceUseCase getAttendance;

  AttendanceBloc({
    required this.checkIn,
    required this.checkOut,
    required this.getAttendance,
  }) : super(AttendanceInitial()) {
    on<CheckInEvent>(_onCheckIn);
    on<CheckOutEvent>(_onCheckOut);
    on<GetAttendanceEvent>(_onGetAttendance);
  }

  Future<void> _onCheckIn(
    CheckInEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    
    final result = await checkIn(CheckInParams(
      employeeId: event.employeeId,
      checkInTime: event.checkInTime,
    ));
    
    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendance) => emit(AttendanceCheckedIn(attendance)),
    );
  }

  Future<void> _onCheckOut(
    CheckOutEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    
    final result = await checkOut(CheckOutParams(
      attendanceId: event.attendanceId,
      checkOutTime: event.checkOutTime,
    ));
    
    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendance) => emit(AttendanceCheckedOut(attendance)),
    );
  }

  Future<void> _onGetAttendance(
    GetAttendanceEvent event,
    Emitter<AttendanceState> emit,
  ) async {
    emit(AttendanceLoading());
    
    final result = await getAttendance(GetAttendanceParams(
      employeeId: event.employeeId,
      startDate: event.startDate,
      endDate: event.endDate,
    ));
    
    result.fold(
      (failure) => emit(AttendanceError(failure.message)),
      (attendanceList) => emit(AttendanceLoaded(attendanceList)),
    );
  }
}
