import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/task.dart' as task_entity;
import '../../../domain/usecases/task/create_task_usecase.dart';
import '../../../domain/usecases/task/update_task_usecase.dart';
import '../../../domain/usecases/task/get_tasks_usecase.dart';

part 'task_event.dart';
part 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final CreateTaskUseCase createTask;
  final UpdateTaskUseCase updateTask;
  final GetTasksUseCase getTasks;

  TaskBloc({
    required this.createTask,
    required this.updateTask,
    required this.getTasks,
  }) : super(TaskInitial()) {
    on<CreateTaskEvent>(_onCreateTask);
    on<UpdateTaskEvent>(_onUpdateTask);
    on<GetTasksEvent>(_onGetTasks);
  }

  Future<void> _onCreateTask(
    CreateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    
    final result = await createTask(event.task);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (task) => emit(TaskCreated(task)),
    );
  }

  Future<void> _onUpdateTask(
    UpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    
    final result = await updateTask(event.task);
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (task) => emit(TaskUpdated(task)),
    );
  }

  Future<void> _onGetTasks(
    GetTasksEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    
    final result = await getTasks(GetTasksParams(
      projectId: event.projectId,
      assigneeId: event.assigneeId,
    ));
    
    result.fold(
      (failure) => emit(TaskError(failure.message)),
      (tasks) => emit(TaskLoaded(tasks)),
    );
  }
}
