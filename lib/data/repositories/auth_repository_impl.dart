import 'package:dartz/dartz.dart';
import '../../core/error/failures.dart';
import '../../domain/entities/auth_data.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final AuthLocalDataSource localDataSource;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, AuthData>> login({required String email, required String password}) async {
    try {
      print('AuthRepository: Attempting login for email: $email');
      final authDataModel = await remoteDataSource.login(email: email, password: password);
      print('AuthRepository: Login successful, caching auth data');
      await localDataSource.cacheAuthData(authDataModel);
      print('AuthRepository: Auth data cached successfully');
      return Right(authDataModel.toEntity());
    } on Exception catch (e) {
      print('AuthRepository: Login failed with exception: $e');
      if (e.toString().contains('user-not-found')) {
        return Left(AuthFailure('No user found with this email address.'));
      } else if (e.toString().contains('wrong-password')) {
        return Left(AuthFailure('Incorrect password. Please try again.'));
      } else if (e.toString().contains('invalid-email')) {
        return Left(AuthFailure('Invalid email address format.'));
      } else if (e.toString().contains('user-disabled')) {
        return Left(AuthFailure('This account has been disabled.'));
      } else if (e.toString().contains('too-many-requests')) {
        return Left(AuthFailure('Too many failed attempts. Please try again later.'));
      } else {
        return Left(AuthFailure('Login failed: ${e.toString()}'));
      }
    } catch (e) {
      print('AuthRepository: Login failed with error: $e');
      return Left(ServerFailure('Login failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.clearAuthData();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Logout failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, AuthData>> checkAuthStatus() async {
    try {
      final cachedAuthData = await localDataSource.getCachedAuthData();
      if (cachedAuthData != null) {
        return Right(cachedAuthData.toEntity());
      }
      
      final remoteAuthData = await remoteDataSource.getCurrentUser();
      if (remoteAuthData != null) {
        await localDataSource.cacheAuthData(remoteAuthData);
        return Right(remoteAuthData.toEntity());
      }
      
      return Left(CacheFailure('No authenticated user found'));
    } catch (e) {
      return Left(CacheFailure('Failed to check auth status: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, AuthData>> refreshToken() async {
    try {
      final cachedAuthData = await localDataSource.getCachedAuthData();
      if (cachedAuthData?.user.refreshToken == null) {
        return Left(CacheFailure('No refresh token available'));
      }
      
      final authDataModel = await remoteDataSource.refreshToken(cachedAuthData!.user.refreshToken!);
      await localDataSource.cacheAuthData(authDataModel);
      return Right(authDataModel.toEntity());
    } catch (e) {
      return Left(ServerFailure('Token refresh failed: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> isLoggedIn() async {
    try {
      final cachedAuthData = await localDataSource.getCachedAuthData();
      if (cachedAuthData == null) {
        return const Right(false);
      }
      
      // Check if token is expired
      if (cachedAuthData.expiresAt.isBefore(DateTime.now())) {
        return const Right(false);
      }
      
      return const Right(true);
    } catch (e) {
      return Left(CacheFailure('Failed to check login status: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({required String email}) async {
    try {
      // TODO: Implement password reset API call
      throw UnimplementedError('Password reset not implemented');
    } catch (e) {
      return Left(ServerFailure('Password reset failed: ${e.toString()}'));
    }
  }
}
