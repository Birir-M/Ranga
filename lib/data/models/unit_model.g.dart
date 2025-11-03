// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unit_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UnitModelAdapter extends TypeAdapter<UnitModel> {
  @override
  final int typeId = 0;

  @override
  UnitModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UnitModel(
      id: fields[0] as String,
      code: fields[1] as String,
      name: fields[2] as String,
      credits: fields[3] as int,
      semester: fields[4] as String,
      prerequisites: (fields[5] as List).cast<String>(),
      isCompleted: fields[6] as bool?,
      isOfferedThisSemester: fields[7] as bool?,
      isSpecializationUnit: fields[8] as bool?,
    );
  }

  @override
  void write(BinaryWriter writer, UnitModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.code)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.credits)
      ..writeByte(4)
      ..write(obj.semester)
      ..writeByte(5)
      ..write(obj.prerequisites)
      ..writeByte(6)
      ..write(obj.isCompleted)
      ..writeByte(7)
      ..write(obj.isOfferedThisSemester)
      ..writeByte(8)
      ..write(obj.isSpecializationUnit);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UnitModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$UnitModelImpl _$$UnitModelImplFromJson(Map<String, dynamic> json) =>
    _$UnitModelImpl(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      credits: (json['credits'] as num).toInt(),
      semester: json['semester'] as String,
      prerequisites: (json['prerequisites'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      isCompleted: json['isCompleted'] as bool?,
      isOfferedThisSemester: json['isOfferedThisSemester'] as bool?,
      isSpecializationUnit: json['isSpecializationUnit'] as bool?,
    );

Map<String, dynamic> _$$UnitModelImplToJson(_$UnitModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'name': instance.name,
      'credits': instance.credits,
      'semester': instance.semester,
      'prerequisites': instance.prerequisites,
      'isCompleted': instance.isCompleted,
      'isOfferedThisSemester': instance.isOfferedThisSemester,
      'isSpecializationUnit': instance.isSpecializationUnit,
    };
