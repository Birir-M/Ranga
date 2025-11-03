import 'package:hive/hive.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'class_schedule_model.freezed.dart';
part 'class_schedule_model.g.dart';

@freezed
@HiveType(typeId: 1)
class ClassScheduleModel with _$ClassScheduleModel {
  const factory ClassScheduleModel({
    @HiveField(0) required String unitCode,
    @HiveField(1) required String day,
    @HiveField(2) required String time,
    @HiveField(3) required String location,
    @HiveField(4) required String type,
    @HiveField(5) required String instructor,
    @HiveField(6) required String unitName,
  }) = _ClassScheduleModel;

  factory ClassScheduleModel.fromJson(Map<String, dynamic> json) =>
      _$ClassScheduleModelFromJson(json);
}
