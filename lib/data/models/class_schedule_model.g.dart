// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'class_schedule_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ClassScheduleModelAdapter extends TypeAdapter<ClassScheduleModel> {
  @override
  final int typeId = 1;

  @override
  ClassScheduleModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ClassScheduleModel(
      unitCode: fields[0] as String,
      day: fields[1] as String,
      time: fields[2] as String,
      location: fields[3] as String,
      type: fields[4] as String,
      instructor: fields[5] as String,
      unitName: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ClassScheduleModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.unitCode)
      ..writeByte(1)
      ..write(obj.day)
      ..writeByte(2)
      ..write(obj.time)
      ..writeByte(3)
      ..write(obj.location)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.instructor)
      ..writeByte(6)
      ..write(obj.unitName);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ClassScheduleModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ClassScheduleModelImpl _$$ClassScheduleModelImplFromJson(
        Map<String, dynamic> json) =>
    _$ClassScheduleModelImpl(
      unitCode: json['unitCode'] as String,
      day: json['day'] as String,
      time: json['time'] as String,
      location: json['location'] as String,
      type: json['type'] as String,
      instructor: json['instructor'] as String,
      unitName: json['unitName'] as String,
    );

Map<String, dynamic> _$$ClassScheduleModelImplToJson(
        _$ClassScheduleModelImpl instance) =>
    <String, dynamic>{
      'unitCode': instance.unitCode,
      'day': instance.day,
      'time': instance.time,
      'location': instance.location,
      'type': instance.type,
      'instructor': instance.instructor,
      'unitName': instance.unitName,
    };
