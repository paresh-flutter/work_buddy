import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/employee.dart';
import '../../../domain/usecases/employee/get_employees_usecase.dart';
import '../../../domain/usecases/employee/create_employee_usecase.dart';
import '../../../domain/usecases/employee/update_employee_usecase.dart';
import '../../../core/usecases/usecase.dart';

part 'employee_event.dart';
part 'employee_state.dart';

class EmployeeBloc extends Bloc<EmployeeEvent, EmployeeState> {
  final GetEmployeesUseCase getEmployees;
  final CreateEmployeeUseCase createEmployee;
  final UpdateEmployeeUseCase updateEmployee;

  EmployeeBloc({
    required this.getEmployees,
    required this.createEmployee,
    required this.updateEmployee,
  }) : super(EmployeeInitial()) {
    on<GetEmployeesEvent>(_onGetEmployees);
    on<CreateEmployeeEvent>(_onCreateEmployee);
    on<UpdateEmployeeEvent>(_onUpdateEmployee);
  }

  Future<void> _onGetEmployees(
    GetEmployeesEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeeLoading());
    
    final result = await getEmployees(NoParams());
    
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employees) => emit(EmployeeLoaded(employees)),
    );
  }

  Future<void> _onCreateEmployee(
    CreateEmployeeEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeeLoading());
    
    final result = await createEmployee(event.employee);
    
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employee) => emit(EmployeeCreated(employee)),
    );
  }

  Future<void> _onUpdateEmployee(
    UpdateEmployeeEvent event,
    Emitter<EmployeeState> emit,
  ) async {
    emit(EmployeeLoading());
    
    final result = await updateEmployee(event.employee);
    
    result.fold(
      (failure) => emit(EmployeeError(failure.message)),
      (employee) => emit(EmployeeUpdated(employee)),
    );
  }
}
