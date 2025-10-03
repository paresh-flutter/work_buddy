import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/auth_data.dart';
import 'user_model.dart';

part 'auth_data_model.g.dart';

@HiveType(typeId: 6)
@JsonSerializable()
class AuthDataModel extends Equatable {
  @HiveField(0)
  final UserModel user;

  @HiveField(1)
  final String token;

  @HiveField(2)
  final String? refreshToken;

  @HiveField(3)
  final DateTime expiresAt;

  const AuthDataModel({
    required this.user,
    required this.token,
    this.refreshToken,
    required this.expiresAt,
  });

  // Conversion methods
  AuthData toEntity() {
    return AuthData(
      user: user.toEntity(),
      token: token,
      refreshToken: refreshToken,
      expiresAt: expiresAt,
    );
  }

  factory AuthDataModel.fromEntity(AuthData entity) {
    return AuthDataModel(
      user: UserModel.fromEntity(entity.user),
      token: entity.token,
      refreshToken: entity.refreshToken,
      expiresAt: entity.expiresAt,
    );
  }

  factory AuthDataModel.fromJson(Map<String, dynamic> json) =>
      _$AuthDataModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuthDataModelToJson(this);

  AuthDataModel copyWith({
    UserModel? user,
    String? token,
    String? refreshToken,
    DateTime? expiresAt,
  }) {
    return AuthDataModel(
      user: user ?? this.user,
      token: token ?? this.token,
      refreshToken: refreshToken ?? this.refreshToken,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  @override
  List<Object?> get props => [user, token, refreshToken, expiresAt];
}
