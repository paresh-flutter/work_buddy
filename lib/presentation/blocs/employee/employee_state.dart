part of 'employee_bloc.dart';

abstract class EmployeeState extends Equatable {
  const EmployeeState();

  @override
  List<Object> get props => [];
}

class EmployeeInitial extends EmployeeState {}

class EmployeeLoading extends EmployeeState {}

class EmployeeLoaded extends EmployeeState {
  final List<Employee> employees;

  const EmployeeLoaded(this.employees);

  @override
  List<Object> get props => [employees];
}

class EmployeeCreated extends EmployeeState {
  final Employee employee;

  const EmployeeCreated(this.employee);

  @override
  List<Object> get props => [employee];
}

class EmployeeUpdated extends EmployeeState {
  final Employee employee;

  const EmployeeUpdated(this.employee);

  @override
  List<Object> get props => [employee];
}

class EmployeeError extends EmployeeState {
  final String message;

  const EmployeeError(this.message);

  @override
  List<Object> get props => [message];
}
