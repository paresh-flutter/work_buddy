import 'package:dartz/dartz.dart';
import '../entities/project.dart';
import '../../core/error/failures.dart';

abstract class ProjectRepository {
  Future<Either<Failure, List<Project>>> getProjects();
  Future<Either<Failure, Project>> getProject(String id);
  Future<Either<Failure, Project>> createProject(Project project);
  Future<Either<Failure, Project>> updateProject(Project project);
  Future<Either<Failure, void>> deleteProject(String id);
}
