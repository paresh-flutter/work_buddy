import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/project.dart';
import '../../../domain/usecases/project/create_project_usecase.dart';
import '../../../domain/usecases/project/get_projects_usecase.dart';
import '../../../core/usecases/usecase.dart';

part 'project_event.dart';
part 'project_state.dart';

class ProjectBloc extends Bloc<ProjectEvent, ProjectState> {
  final CreateProjectUseCase createProject;
  final GetProjectsUseCase getProjects;

  ProjectBloc({
    required this.createProject,
    required this.getProjects,
  }) : super(ProjectInitial()) {
    on<CreateProjectEvent>(_onCreateProject);
    on<GetProjectsEvent>(_onGetProjects);
  }

  Future<void> _onCreateProject(
    CreateProjectEvent event,
    Emitter<ProjectState> emit,
  ) async {
    emit(ProjectLoading());
    
    final result = await createProject(event.project);
    
    result.fold(
      (failure) => emit(ProjectError(failure.message)),
      (project) => emit(ProjectCreated(project)),
    );
  }

  Future<void> _onGetProjects(
    GetProjectsEvent event,
    Emitter<ProjectState> emit,
  ) async {
    emit(ProjectLoading());
    
    final result = await getProjects(NoParams());
    
    result.fold(
      (failure) => emit(ProjectError(failure.message)),
      (projects) => emit(ProjectLoaded(projects)),
    );
  }
}
