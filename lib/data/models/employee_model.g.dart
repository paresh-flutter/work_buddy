// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'employee_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class EmployeeModelAdapter extends TypeAdapter<EmployeeModel> {
  @override
  final int typeId = 7;

  @override
  EmployeeModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EmployeeModel(
      id: fields[0] as String,
      firstName: fields[1] as String,
      lastName: fields[2] as String,
      email: fields[3] as String,
      phone: fields[4] as String?,
      department: fields[5] as String,
      designation: fields[6] as String,
      employeeId: fields[7] as String,
      dateOfJoining: fields[8] as DateTime,
      managerId: fields[9] as String?,
      salary: fields[10] as double,
      status: fields[11] as String,
      profileImageUrl: fields[12] as String?,
      address: fields[13] as String?,
      dateOfBirth: fields[14] as DateTime?,
      emergencyContact: fields[15] as String?,
      emergencyContactPhone: fields[16] as String?,
      createdAt: fields[17] as DateTime,
      updatedAt: fields[18] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, EmployeeModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.firstName)
      ..writeByte(2)
      ..write(obj.lastName)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.department)
      ..writeByte(6)
      ..write(obj.designation)
      ..writeByte(7)
      ..write(obj.employeeId)
      ..writeByte(8)
      ..write(obj.dateOfJoining)
      ..writeByte(9)
      ..write(obj.managerId)
      ..writeByte(10)
      ..write(obj.salary)
      ..writeByte(11)
      ..write(obj.status)
      ..writeByte(12)
      ..write(obj.profileImageUrl)
      ..writeByte(13)
      ..write(obj.address)
      ..writeByte(14)
      ..write(obj.dateOfBirth)
      ..writeByte(15)
      ..write(obj.emergencyContact)
      ..writeByte(16)
      ..write(obj.emergencyContactPhone)
      ..writeByte(17)
      ..write(obj.createdAt)
      ..writeByte(18)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EmployeeModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

EmployeeModel _$EmployeeModelFromJson(Map<String, dynamic> json) =>
    EmployeeModel(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      department: json['department'] as String,
      designation: json['designation'] as String,
      employeeId: json['employeeId'] as String,
      dateOfJoining: DateTime.parse(json['dateOfJoining'] as String),
      managerId: json['managerId'] as String?,
      salary: (json['salary'] as num).toDouble(),
      status: json['status'] as String,
      profileImageUrl: json['profileImageUrl'] as String?,
      address: json['address'] as String?,
      dateOfBirth: json['dateOfBirth'] == null
          ? null
          : DateTime.parse(json['dateOfBirth'] as String),
      emergencyContact: json['emergencyContact'] as String?,
      emergencyContactPhone: json['emergencyContactPhone'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$EmployeeModelToJson(EmployeeModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'firstName': instance.firstName,
      'lastName': instance.lastName,
      'email': instance.email,
      'phone': instance.phone,
      'department': instance.department,
      'designation': instance.designation,
      'employeeId': instance.employeeId,
      'dateOfJoining': instance.dateOfJoining.toIso8601String(),
      'managerId': instance.managerId,
      'salary': instance.salary,
      'status': instance.status,
      'profileImageUrl': instance.profileImageUrl,
      'address': instance.address,
      'dateOfBirth': instance.dateOfBirth?.toIso8601String(),
      'emergencyContact': instance.emergencyContact,
      'emergencyContactPhone': instance.emergencyContactPhone,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
