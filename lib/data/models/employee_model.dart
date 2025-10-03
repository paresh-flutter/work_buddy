import 'package:hive/hive.dart';
import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/employee.dart';

part 'employee_model.g.dart';

@HiveType(typeId: 7)
@JsonSerializable()
class EmployeeModel extends Equatable {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String firstName;

  @HiveField(2)
  final String lastName;

  @HiveField(3)
  final String email;

  @HiveField(4)
  final String? phone;

  @HiveField(5)
  final String department;

  @HiveField(6)
  final String designation;

  @HiveField(7)
  final String employeeId;

  @HiveField(8)
  final DateTime dateOfJoining;

  @HiveField(9)
  final String? managerId;

  @HiveField(10)
  final double salary;

  @HiveField(11)
  final String status; // 'active', 'inactive', 'terminated'

  @HiveField(12)
  final String? profileImageUrl;

  @HiveField(13)
  final String? address;

  @HiveField(14)
  final DateTime? dateOfBirth;

  @HiveField(15)
  final String? emergencyContact;

  @HiveField(16)
  final String? emergencyContactPhone;

  @HiveField(17)
  final DateTime createdAt;

  @HiveField(18)
  final DateTime updatedAt;

  const EmployeeModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phone,
    required this.department,
    required this.designation,
    required this.employeeId,
    required this.dateOfJoining,
    this.managerId,
    required this.salary,
    required this.status,
    this.profileImageUrl,
    this.address,
    this.dateOfBirth,
    this.emergencyContact,
    this.emergencyContactPhone,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  bool get isActive => status == 'active';

  // Conversion methods
  Employee toEntity() {
    return Employee(
      id: id,
      name: '$firstName $lastName',
      email: email,
      phone: phone,
      department: department,
      designation: designation,
      role: 'staff', // Default role
      joiningDate: dateOfJoining,
      managerId: managerId,
      salary: salary,
      isActive: status == 'active',
      profileImageUrl: profileImageUrl,
      address: address,
      emergencyContact: emergencyContact,
      skills: const [],
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  factory EmployeeModel.fromEntity(Employee entity) {
    return EmployeeModel(
      id: entity.id,
      firstName: entity.firstName,
      lastName: entity.lastName,
      email: entity.email,
      phone: entity.phone,
      department: entity.department,
      designation: entity.designation,
      employeeId: entity.employeeId,
      dateOfJoining: entity.joiningDate,
      managerId: entity.managerId,
      salary: entity.salary,
      status: entity.status,
      profileImageUrl: entity.profileImageUrl,
      address: entity.address,
      dateOfBirth: null,
      emergencyContact: entity.emergencyContact,
      emergencyContactPhone: null,
      createdAt: entity.createdAt ?? DateTime.now(),
      updatedAt: entity.updatedAt ?? DateTime.now(),
    );
  }

  factory EmployeeModel.fromJson(Map<String, dynamic> json) =>
      _$EmployeeModelFromJson(json);

  Map<String, dynamic> toJson() => _$EmployeeModelToJson(this);

  EmployeeModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? department,
    String? designation,
    String? employeeId,
    DateTime? dateOfJoining,
    String? managerId,
    double? salary,
    String? status,
    String? profileImageUrl,
    String? address,
    DateTime? dateOfBirth,
    String? emergencyContact,
    String? emergencyContactPhone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EmployeeModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      department: department ?? this.department,
      designation: designation ?? this.designation,
      employeeId: employeeId ?? this.employeeId,
      dateOfJoining: dateOfJoining ?? this.dateOfJoining,
      managerId: managerId ?? this.managerId,
      salary: salary ?? this.salary,
      status: status ?? this.status,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      address: address ?? this.address,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      emergencyContact: emergencyContact ?? this.emergencyContact,
      emergencyContactPhone: emergencyContactPhone ?? this.emergencyContactPhone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        firstName,
        lastName,
        email,
        phone,
        department,
        designation,
        employeeId,
        dateOfJoining,
        managerId,
        salary,
        status,
        profileImageUrl,
        address,
        dateOfBirth,
        emergencyContact,
        emergencyContactPhone,
        createdAt,
        updatedAt,
      ];
}
