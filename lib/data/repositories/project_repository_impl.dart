import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/project_local_datasource.dart';
import '../datasources/project_remote_datasource.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  final ProjectRemoteDataSource remoteDataSource;
  final ProjectLocalDataSource localDataSource;

  ProjectRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, List<Project>>> getProjects() async {
    try {
      final projects = await remoteDataSource.getAllProjects();
      await localDataSource.cacheProjects(projects);
      return Right(projects.map((project) => project.toEntity()).toList());
    } catch (e) {
      try {
        final cachedProjects = await localDataSource.getCachedProjects();
        return Right(cachedProjects.map((project) => project.toEntity()).toList());
      } catch (cacheError) {
        return Left(ServerFailure('Failed to get projects: ${e.toString()}'));
      }
    }
  }

  @override
  Future<Either<Failure, Project>> getProject(String id) async {
    try {
      final project = await remoteDataSource.getProjectById(id);
      return Right(project.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to get project: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Project>> createProject(Project project) async {
    try {
      final projectModel = ProjectModel.fromEntity(project);
      final createdProject = await remoteDataSource.createProject(projectModel);
      return Right(createdProject.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to create project: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Project>> updateProject(Project project) async {
    try {
      final projectModel = ProjectModel.fromEntity(project);
      final updatedProject = await remoteDataSource.updateProject(projectModel);
      return Right(updatedProject.toEntity());
    } catch (e) {
      return Left(ServerFailure('Failed to update project: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProject(String id) async {
    try {
      await remoteDataSource.deleteProject(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Failed to delete project: ${e.toString()}'));
    }
  }
}
