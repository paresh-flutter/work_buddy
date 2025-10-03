import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/task.dart' as task_entity;
import '../../repositories/task_repository.dart';

class GetTasksParams {
  final String? projectId;
  final String? assigneeId;

  GetTasksParams({this.projectId, this.assigneeId});
}

class GetTasksUseCase implements UseCase<List<task_entity.Task>, GetTasksParams> {
  final TaskRepository repository;

  GetTasksUseCase(this.repository);

  @override
  Future<Either<Failure, List<task_entity.Task>>> call(GetTasksParams params) async {
    return await repository.getTasks(
      projectId: params.projectId,
      assigneeId: params.assigneeId,
    );
  }
}
