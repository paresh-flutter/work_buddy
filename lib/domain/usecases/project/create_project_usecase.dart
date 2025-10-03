import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/project.dart';
import '../../repositories/project_repository.dart';

class CreateProjectUseCase implements UseCase<Project, Project> {
  final ProjectRepository repository;

  CreateProjectUseCase(this.repository);

  @override
  Future<Either<Failure, Project>> call(Project params) async {
    return await repository.createProject(params);
  }
}
