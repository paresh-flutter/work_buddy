import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/task.dart' as task_entity;
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;
  final TaskLocalDataSource localDataSource;

  TaskRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<task_entity.Task>>> getTasks({String? projectId, String? assigneeId}) async {
    try {
      final tasks = await remoteDataSource.getTasksByUserId(assigneeId ?? '');
      await localDataSource.cacheTasks(tasks);
      return Right(tasks.map((task) => task.toEntity()).toList());
    } catch (e) {
      try {
        final cachedTasks = await localDataSource.getCachedTasks();
        return Right(cachedTasks.map((task) => task.toEntity()).toList());
      } catch (cacheError) {
        return Left(ServerFailure('Failed to get tasks: ${e.toString()}'));
      }
    }
  }

  @override
  Future<Either<Failure, task_entity.Task>> getTask(String id) async {
    try {
      final task = await remoteDataSource.getTaskById(id);
      return Right(task.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to get task: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, task_entity.Task>> createTask(task_entity.Task task) async {
    try {
      final taskModel = TaskModel.fromEntity(task);
      final createdTask = await remoteDataSource.createTask(taskModel);
      return Right(createdTask.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to create task: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, task_entity.Task>> updateTask(task_entity.Task task) async {
    try {
      final taskModel = TaskModel.fromEntity(task);
      final updatedTask = await remoteDataSource.updateTask(taskModel);
      return Right(updatedTask.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to update task: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTask(String id) async {
    try {
      await remoteDataSource.deleteTask(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to delete task: ${e.toString()}'));
    }
  }
}
