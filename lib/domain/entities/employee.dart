import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String department;
  final String designation;
  final String role;
  final DateTime joiningDate;
  final String? managerId;
  final double salary;
  final bool isActive;
  final String? profileImageUrl;
  final String? address;
  final String? emergencyContact;
  final List<String> skills;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Computed properties for backward compatibility
  String get firstName => name.split(' ').first;
  String get lastName => name.split(' ').length > 1 ? name.split(' ').last : '';
  String get employeeId => id;
  DateTime get dateOfJoining => joiningDate;
  String get status => isActive ? 'active' : 'inactive';

  const Employee({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.department,
    required this.designation,
    required this.role,
    required this.joiningDate,
    this.managerId,
    required this.salary,
    required this.isActive,
    this.profileImageUrl,
    this.address,
    this.emergencyContact,
    this.skills = const [],
    this.createdAt,
    this.updatedAt,
  });

  Employee copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? department,
    String? designation,
    String? role,
    DateTime? joiningDate,
    String? managerId,
    double? salary,
    bool? isActive,
    String? profileImageUrl,
    String? address,
    String? emergencyContact,
    List<String>? skills,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Employee(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      role: role ?? this.role,
      joiningDate: joiningDate ?? this.joiningDate,
      managerId: managerId ?? this.managerId,
      salary: salary ?? this.salary,
      isActive: isActive ?? this.isActive,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      address: address ?? this.address,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      skills: skills ?? this.skills,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        phone,
        department,
        designation,
        role,
        joiningDate,
        managerId,
        salary,
        isActive,
        profileImageUrl,
        address,
        emergencyContact,
        skills,
        createdAt,
        updatedAt,
      ];
}
