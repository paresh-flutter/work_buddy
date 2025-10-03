import 'package:dartz/dartz.dart';
import '../../../core/error/failures.dart';
import '../../entities/auth_data.dart';
import '../../repositories/auth_repository.dart';

class CheckAuthStatusUseCase {
  final AuthRepository repository;

  CheckAuthStatusUseCase(this.repository);

  Future<Either<Failure, AuthData>> call() async {
    return await repository.checkAuthStatus();
  }
}
