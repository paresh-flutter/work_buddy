import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class UserModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String firstName;

  @HiveField(3)
  final String lastName;

  @HiveField(4)
  final String role; // admin, manager, staff

  @HiveField(5)
  final String department;

  @HiveField(6)
  final String? position;

  @HiveField(7)
  final String? managerId;

  @HiveField(8)
  final String? profileImageUrl;

  @HiveField(9)
  final String? phoneNumber;

  @HiveField(10)
  final DateTime joinDate;

  @HiveField(11)
  final bool isActive;

  @HiveField(12)
  final DateTime? lastLoginAt;

  @HiveField(13)
  final Map<String, dynamic>? employeeDetails;

  @HiveField(14)
  final String? refreshToken;

  const UserModel({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.role,
    required this.department,
    this.position,
    this.managerId,
    this.profileImageUrl,
    this.phoneNumber,
    required this.joinDate,
    this.isActive = true,
    this.lastLoginAt,
    this.employeeDetails,
    this.refreshToken,
  });

  String get fullName => '$firstName $lastName';

  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isManager => role.toLowerCase() == 'manager';
  bool get isStaff => role.toLowerCase() == 'staff';

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserModel copyWith({
    String? id,
    String? email,
    String? firstName,
    String? lastName,
    String? role,
    String? department,
    String? position,
    String? managerId,
    String? profileImageUrl,
    String? phoneNumber,
    DateTime? joinDate,
    bool? isActive,
    DateTime? lastLoginAt,
    Map<String, dynamic>? employeeDetails,
    String? refreshToken,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      role: role ?? this.role,
      department: department ?? this.department,
      position: position ?? this.position,
      managerId: managerId ?? this.managerId,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      joinDate: joinDate ?? this.joinDate,
      isActive: isActive ?? this.isActive,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      employeeDetails: employeeDetails ?? this.employeeDetails,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }

  // Conversion methods
  User toEntity() {
    return User(
      id: id,
      name: fullName,
      email: email,
      role: role,
      profilePicture: profileImageUrl,
      phone: phoneNumber,
      department: department,
      designation: position,
      dateOfJoining: joinDate,
      isActive: isActive,
      refreshToken: refreshToken,
      createdAt: joinDate,
      updatedAt: lastLoginAt ?? joinDate,
    );
  }

  factory UserModel.fromEntity(User entity) {
    final nameParts = entity.name.split(' ');
    return UserModel(
      id: entity.id,
      email: entity.email,
      firstName: nameParts.isNotEmpty ? nameParts.first : '',
      lastName: nameParts.length > 1 ? nameParts.skip(1).join(' ') : '',
      role: entity.role,
      department: entity.department ?? '',
      position: entity.designation,
      profileImageUrl: entity.profilePicture,
      phoneNumber: entity.phone,
      joinDate: entity.dateOfJoining ?? entity.createdAt,
      isActive: entity.isActive,
      lastLoginAt: entity.updatedAt,
      refreshToken: entity.refreshToken,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        firstName,
        lastName,
        role,
        department,
        position,
        managerId,
        profileImageUrl,
        phoneNumber,
        joinDate,
        isActive,
        lastLoginAt,
        employeeDetails,
        refreshToken,
      ];
}
