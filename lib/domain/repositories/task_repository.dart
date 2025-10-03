import 'package:dartz/dartz.dart';
import '../entities/task.dart' as task_entity;
import '../../core/error/failures.dart';

abstract class TaskRepository {
  Future<Either<Failure, List<task_entity.Task>>> getTasks({String? projectId, String? assigneeId});
  Future<Either<Failure, task_entity.Task>> getTask(String id);
  Future<Either<Failure, task_entity.Task>> createTask(task_entity.Task task);
  Future<Either<Failure, task_entity.Task>> updateTask(task_entity.Task task);
  Future<Either<Failure, void>> deleteTask(String id);
}
