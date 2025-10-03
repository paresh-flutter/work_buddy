part of 'task_bloc.dart';

abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

class CreateTaskEvent extends TaskEvent {
  final task_entity.Task task;

  const CreateTaskEvent(this.task);

  @override
  List<Object> get props => [task];
}

class UpdateTaskEvent extends TaskEvent {
  final task_entity.Task task;

  const UpdateTaskEvent(this.task);

  @override
  List<Object> get props => [task];
}

class GetTasksEvent extends TaskEvent {
  final String? projectId;
  final String? assigneeId;

  const GetTasksEvent({this.projectId, this.assigneeId});

  @override
  List<Object?> get props => [projectId, assigneeId];
}

class DeleteTaskEvent extends TaskEvent {
  final String taskId;

  const DeleteTaskEvent(this.taskId);

  @override
  List<Object> get props => [taskId];
}
