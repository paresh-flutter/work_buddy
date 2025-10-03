import 'package:equatable/equatable.dart';
import 'user.dart';

class AuthData extends Equatable {
  final User user;
  final String token;
  final String? refreshToken;
  final DateTime expiresAt;

  const AuthData({
    required this.user,
    required this.token,
    this.refreshToken,
    required this.expiresAt,
  });

  @override
  List<Object?> get props => [user, token, refreshToken, expiresAt];
}
