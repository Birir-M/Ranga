// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'class_schedule_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ClassScheduleModel _$ClassScheduleModelFromJson(Map<String, dynamic> json) {
  return _ClassScheduleModel.fromJson(json);
}

/// @nodoc
mixin _$ClassScheduleModel {
  @HiveField(0)
  String get unitCode => throw _privateConstructorUsedError;
  @HiveField(1)
  String get day => throw _privateConstructorUsedError;
  @HiveField(2)
  String get time => throw _privateConstructorUsedError;
  @HiveField(3)
  String get location => throw _privateConstructorUsedError;
  @HiveField(4)
  String get type => throw _privateConstructorUsedError;
  @HiveField(5)
  String get instructor => throw _privateConstructorUsedError;
  @HiveField(6)
  String get unitName => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ClassScheduleModelCopyWith<ClassScheduleModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ClassScheduleModelCopyWith<$Res> {
  factory $ClassScheduleModelCopyWith(
          ClassScheduleModel value, $Res Function(ClassScheduleModel) then) =
      _$ClassScheduleModelCopyWithImpl<$Res, ClassScheduleModel>;
  @useResult
  $Res call(
      {@HiveField(0) String unitCode,
      @HiveField(1) String day,
      @HiveField(2) String time,
      @HiveField(3) String location,
      @HiveField(4) String type,
      @HiveField(5) String instructor,
      @HiveField(6) String unitName});
}

/// @nodoc
class _$ClassScheduleModelCopyWithImpl<$Res, $Val extends ClassScheduleModel>
    implements $ClassScheduleModelCopyWith<$Res> {
  _$ClassScheduleModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? unitCode = null,
    Object? day = null,
    Object? time = null,
    Object? location = null,
    Object? type = null,
    Object? instructor = null,
    Object? unitName = null,
  }) {
    return _then(_value.copyWith(
      unitCode: null == unitCode
          ? _value.unitCode
          : unitCode // ignore: cast_nullable_to_non_nullable
              as String,
      day: null == day
          ? _value.day
          : day // ignore: cast_nullable_to_non_nullable
              as String,
      time: null == time
          ? _value.time
          : time // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      instructor: null == instructor
          ? _value.instructor
          : instructor // ignore: cast_nullable_to_non_nullable
              as String,
      unitName: null == unitName
          ? _value.unitName
          : unitName // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ClassScheduleModelImplCopyWith<$Res>
    implements $ClassScheduleModelCopyWith<$Res> {
  factory _$$ClassScheduleModelImplCopyWith(_$ClassScheduleModelImpl value,
          $Res Function(_$ClassScheduleModelImpl) then) =
      __$$ClassScheduleModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String unitCode,
      @HiveField(1) String day,
      @HiveField(2) String time,
      @HiveField(3) String location,
      @HiveField(4) String type,
      @HiveField(5) String instructor,
      @HiveField(6) String unitName});
}

/// @nodoc
class __$$ClassScheduleModelImplCopyWithImpl<$Res>
    extends _$ClassScheduleModelCopyWithImpl<$Res, _$ClassScheduleModelImpl>
    implements _$$ClassScheduleModelImplCopyWith<$Res> {
  __$$ClassScheduleModelImplCopyWithImpl(_$ClassScheduleModelImpl _value,
      $Res Function(_$ClassScheduleModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? unitCode = null,
    Object? day = null,
    Object? time = null,
    Object? location = null,
    Object? type = null,
    Object? instructor = null,
    Object? unitName = null,
  }) {
    return _then(_$ClassScheduleModelImpl(
      unitCode: null == unitCode
          ? _value.unitCode
          : unitCode // ignore: cast_nullable_to_non_nullable
              as String,
      day: null == day
          ? _value.day
          : day // ignore: cast_nullable_to_non_nullable
              as String,
      time: null == time
          ? _value.time
          : time // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as String,
      instructor: null == instructor
          ? _value.instructor
          : instructor // ignore: cast_nullable_to_non_nullable
              as String,
      unitName: null == unitName
          ? _value.unitName
          : unitName // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ClassScheduleModelImpl implements _ClassScheduleModel {
  const _$ClassScheduleModelImpl(
      {@HiveField(0) required this.unitCode,
      @HiveField(1) required this.day,
      @HiveField(2) required this.time,
      @HiveField(3) required this.location,
      @HiveField(4) required this.type,
      @HiveField(5) required this.instructor,
      @HiveField(6) required this.unitName});

  factory _$ClassScheduleModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$ClassScheduleModelImplFromJson(json);

  @override
  @HiveField(0)
  final String unitCode;
  @override
  @HiveField(1)
  final String day;
  @override
  @HiveField(2)
  final String time;
  @override
  @HiveField(3)
  final String location;
  @override
  @HiveField(4)
  final String type;
  @override
  @HiveField(5)
  final String instructor;
  @override
  @HiveField(6)
  final String unitName;

  @override
  String toString() {
    return 'ClassScheduleModel(unitCode: $unitCode, day: $day, time: $time, location: $location, type: $type, instructor: $instructor, unitName: $unitName)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ClassScheduleModelImpl &&
            (identical(other.unitCode, unitCode) ||
                other.unitCode == unitCode) &&
            (identical(other.day, day) || other.day == day) &&
            (identical(other.time, time) || other.time == time) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.instructor, instructor) ||
                other.instructor == instructor) &&
            (identical(other.unitName, unitName) ||
                other.unitName == unitName));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, unitCode, day, time, location, type, instructor, unitName);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ClassScheduleModelImplCopyWith<_$ClassScheduleModelImpl> get copyWith =>
      __$$ClassScheduleModelImplCopyWithImpl<_$ClassScheduleModelImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ClassScheduleModelImplToJson(
      this,
    );
  }
}

abstract class _ClassScheduleModel implements ClassScheduleModel {
  const factory _ClassScheduleModel(
      {@HiveField(0) required final String unitCode,
      @HiveField(1) required final String day,
      @HiveField(2) required final String time,
      @HiveField(3) required final String location,
      @HiveField(4) required final String type,
      @HiveField(5) required final String instructor,
      @HiveField(6) required final String unitName}) = _$ClassScheduleModelImpl;

  factory _ClassScheduleModel.fromJson(Map<String, dynamic> json) =
      _$ClassScheduleModelImpl.fromJson;

  @override
  @HiveField(0)
  String get unitCode;
  @override
  @HiveField(1)
  String get day;
  @override
  @HiveField(2)
  String get time;
  @override
  @HiveField(3)
  String get location;
  @override
  @HiveField(4)
  String get type;
  @override
  @HiveField(5)
  String get instructor;
  @override
  @HiveField(6)
  String get unitName;
  @override
  @JsonKey(ignore: true)
  _$$ClassScheduleModelImplCopyWith<_$ClassScheduleModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
