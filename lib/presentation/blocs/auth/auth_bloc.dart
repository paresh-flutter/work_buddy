import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/auth/login_usecase.dart';
import '../../../domain/usecases/auth/logout_usecase.dart';
import '../../../domain/usecases/auth/check_auth_status_usecase.dart';
import '../../../core/error/failures.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final LogoutUseCase logoutUseCase;
  final CheckAuthStatusUseCase checkAuthStatusUseCase;

  AuthBloc({
    required this.loginUseCase,
    required this.logoutUseCase,
    required this.checkAuthStatusUseCase,
  }) : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthTokenRefreshRequested>(_onAuthTokenRefreshRequested);
    on<AuthPasswordResetRequested>(_onAuthPasswordResetRequested);
    on<AuthUserUpdated>(_onAuthUserUpdated);
  }

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await checkAuthStatusUseCase.call();
    
    result.fold(
      (failure) => emit(AuthUnauthenticated()),
      (authData) => emit(AuthAuthenticated(
        user: authData.user,
        token: authData.token,
      )),
    );
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    print('AuthBloc: Login requested for email: ${event.email}');
    
    final result = await loginUseCase.call(LoginParams(
      email: event.email,
      password: event.password,
    ));
    
    result.fold(
      (failure) {
        print('AuthBloc: Login failed with failure: $failure');
        final errorMessage = _mapFailureToMessage(failure);
        print('AuthBloc: Mapped error message: $errorMessage');
        emit(AuthError(message: errorMessage));
      },
      (authData) {
        print('AuthBloc: Login successful for user: ${authData.user.email}');
        emit(AuthAuthenticated(
          user: authData.user,
          token: authData.token,
        ));
      },
    );
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    final result = await logoutUseCase.call();
    
    result.fold(
      (failure) => emit(AuthError(message: _mapFailureToMessage(failure))),
      (_) => emit(AuthUnauthenticated()),
    );
  }

  Future<void> _onAuthTokenRefreshRequested(
    AuthTokenRefreshRequested event,
    Emitter<AuthState> emit,
  ) async {
    // Implementation for token refresh
    // This would typically call a refresh token use case
  }

  Future<void> _onAuthPasswordResetRequested(
    AuthPasswordResetRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    
    // Implementation for password reset
    // This would typically call a password reset use case
    
    emit(AuthPasswordResetSent(email: event.email));
  }

  Future<void> _onAuthUserUpdated(
    AuthUserUpdated event,
    Emitter<AuthState> emit,
  ) async {
    // Implementation for user profile updates
    // This would refresh the current user data
  }

  String _mapFailureToMessage(Failure failure) {
    print('AuthBloc: Mapping failure: ${failure.runtimeType} - ${failure.message}');
    
    return switch (failure) {
      ServerFailure() => failure.message.isNotEmpty ? failure.message : 'Server error occurred. Please try again.',
      NetworkFailure() => failure.message.isNotEmpty ? failure.message : 'Network error. Please check your connection.',
      AuthFailure() => failure.message.isNotEmpty ? failure.message : 'Invalid credentials. Please try again.',
      CacheFailure() => failure.message.isNotEmpty ? failure.message : 'Local storage error occurred.',
      _ => failure.message.isNotEmpty ? failure.message : 'An unexpected error occurred.',
    };
  }
}
