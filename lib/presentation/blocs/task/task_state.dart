part of 'task_bloc.dart';

abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object> get props => [];
}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<task_entity.Task> tasks;

  const TaskLoaded(this.tasks);

  @override
  List<Object> get props => [tasks];
}

class TaskCreated extends TaskState {
  final task_entity.Task task;

  const TaskCreated(this.task);

  @override
  List<Object> get props => [task];
}

class TaskUpdated extends TaskState {
  final task_entity.Task task;

  const TaskUpdated(this.task);

  @override
  List<Object> get props => [task];
}

class TaskError extends TaskState {
  final String message;

  const TaskError(this.message);

  @override
  List<Object> get props => [message];
}
