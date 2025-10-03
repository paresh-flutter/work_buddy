part of 'project_bloc.dart';

abstract class ProjectEvent extends Equatable {
  const ProjectEvent();

  @override
  List<Object> get props => [];
}

class CreateProjectEvent extends ProjectEvent {
  final Project project;

  const CreateProjectEvent(this.project);

  @override
  List<Object> get props => [project];
}

class GetProjectsEvent extends ProjectEvent {}

class UpdateProjectEvent extends ProjectEvent {
  final Project project;

  const UpdateProjectEvent(this.project);

  @override
  List<Object> get props => [project];
}

class DeleteProjectEvent extends ProjectEvent {
  final String projectId;

  const DeleteProjectEvent(this.projectId);

  @override
  List<Object> get props => [projectId];
}
