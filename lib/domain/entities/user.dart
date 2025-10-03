import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final String role; // 'admin', 'manager', 'employee'
  final String? profilePicture;
  final String? phone;
  final String? department;
  final String? designation;
  final DateTime? dateOfJoining;
  final bool isActive;
  final String? refreshToken;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Additional properties for UI compatibility
  String get firstName => name.split(' ').first;
  String get fullName => name;
  String? get profileImageUrl => profilePicture;
  String? get position => designation;
  String? get phoneNumber => phone;
  DateTime? get joinDate => dateOfJoining;
  DateTime? get lastLoginAt => updatedAt;
  String? get managerId => null; // TODO: Add managerId field if needed
  
  // Role-based getters
  bool get isAdmin => role.toLowerCase() == 'admin';
  bool get isManager => role.toLowerCase() == 'manager';

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profilePicture,
    this.phone,
    this.department,
    this.designation,
    this.dateOfJoining,
    this.isActive = true,
    this.refreshToken,
    required this.createdAt,
    required this.updatedAt,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profilePicture,
    String? phone,
    String? department,
    String? designation,
    DateTime? dateOfJoining,
    bool? isActive,
    String? refreshToken,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      profilePicture: profilePicture ?? this.profilePicture,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      isActive: isActive ?? this.isActive,
      refreshToken: refreshToken ?? this.refreshToken,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        role,
        profilePicture,
        phone,
        department,
        designation,
        dateOfJoining,
        isActive,
        refreshToken,
        createdAt,
        updatedAt,
      ];
}
