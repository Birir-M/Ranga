import 'package:hive/hive.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uuid/uuid.dart';

part 'unit_model.freezed.dart';
part 'unit_model.g.dart';

@HiveType(typeId: 0)
@freezed
class UnitModel with _$UnitModel {
  const factory UnitModel({
    @HiveField(0) required String id,
    @HiveField(1) required String code,
    @HiveField(2) required String name,
    @HiveField(3) required int credits,
    @HiveField(4) required String semester,
    @HiveField(5) required List<String> prerequisites,
    @HiveField(6) bool? isCompleted,
    @HiveField(7) bool? isOfferedThisSemester,
    @HiveField(8) bool? isSpecializationUnit, // Add this field
  }) = _UnitModel;

  factory UnitModel.fromJson(Map<String, dynamic> json) =>
      _$UnitModelFromJson(json);

  factory UnitModel.create({
    required String code,
    required String name,
    required int credits,
    required String semester,
    List<String> prerequisites = const [],
    bool isCompleted = false,
    bool isOfferedThisSemester = true,
    bool isSpecializationUnit = false, // Add this parameter
  }) {
    return UnitModel(
      id: const Uuid().v4(), // Use v4 instead of v8
      code: code,
      name: name,
      credits: credits,
      semester: semester,
      prerequisites: prerequisites,
      isCompleted: isCompleted,
      isOfferedThisSemester: isOfferedThisSemester,
      isSpecializationUnit: isSpecializationUnit,
    );
  }
}
