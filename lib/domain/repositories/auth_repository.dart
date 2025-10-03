import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../entities/auth_data.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthData>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, AuthData>> checkAuthStatus();

  Future<Either<Failure, AuthData>> refreshToken();

  Future<Either<Failure, void>> resetPassword({
    required String email,
  });

  Future<Either<Failure, bool>> isLoggedIn();
}
