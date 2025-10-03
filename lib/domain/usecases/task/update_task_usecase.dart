import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/task.dart' as task_entity;
import '../../repositories/task_repository.dart';

class UpdateTaskUseCase implements UseCase<task_entity.Task, task_entity.Task> {
  final TaskRepository repository;

  UpdateTaskUseCase(this.repository);

  @override
  Future<Either<Failure, task_entity.Task>> call(task_entity.Task params) async {
    return await repository.updateTask(params);
  }
}
