// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'unit_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

UnitModel _$UnitModelFromJson(Map<String, dynamic> json) {
  return _UnitModel.fromJson(json);
}

/// @nodoc
mixin _$UnitModel {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  String get code => throw _privateConstructorUsedError;
  @HiveField(2)
  String get name => throw _privateConstructorUsedError;
  @HiveField(3)
  int get credits => throw _privateConstructorUsedError;
  @HiveField(4)
  String get semester => throw _privateConstructorUsedError;
  @HiveField(5)
  List<String> get prerequisites => throw _privateConstructorUsedError;
  @HiveField(6)
  bool? get isCompleted => throw _privateConstructorUsedError;
  @HiveField(7)
  bool? get isOfferedThisSemester => throw _privateConstructorUsedError;
  @HiveField(8)
  bool? get isSpecializationUnit => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $UnitModelCopyWith<UnitModel> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $UnitModelCopyWith<$Res> {
  factory $UnitModelCopyWith(UnitModel value, $Res Function(UnitModel) then) =
      _$UnitModelCopyWithImpl<$Res, UnitModel>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String code,
      @HiveField(2) String name,
      @HiveField(3) int credits,
      @HiveField(4) String semester,
      @HiveField(5) List<String> prerequisites,
      @HiveField(6) bool? isCompleted,
      @HiveField(7) bool? isOfferedThisSemester,
      @HiveField(8) bool? isSpecializationUnit});
}

/// @nodoc
class _$UnitModelCopyWithImpl<$Res, $Val extends UnitModel>
    implements $UnitModelCopyWith<$Res> {
  _$UnitModelCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? code = null,
    Object? name = null,
    Object? credits = null,
    Object? semester = null,
    Object? prerequisites = null,
    Object? isCompleted = freezed,
    Object? isOfferedThisSemester = freezed,
    Object? isSpecializationUnit = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      credits: null == credits
          ? _value.credits
          : credits // ignore: cast_nullable_to_non_nullable
              as int,
      semester: null == semester
          ? _value.semester
          : semester // ignore: cast_nullable_to_non_nullable
              as String,
      prerequisites: null == prerequisites
          ? _value.prerequisites
          : prerequisites // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isCompleted: freezed == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool?,
      isOfferedThisSemester: freezed == isOfferedThisSemester
          ? _value.isOfferedThisSemester
          : isOfferedThisSemester // ignore: cast_nullable_to_non_nullable
              as bool?,
      isSpecializationUnit: freezed == isSpecializationUnit
          ? _value.isSpecializationUnit
          : isSpecializationUnit // ignore: cast_nullable_to_non_nullable
              as bool?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$UnitModelImplCopyWith<$Res>
    implements $UnitModelCopyWith<$Res> {
  factory _$$UnitModelImplCopyWith(
          _$UnitModelImpl value, $Res Function(_$UnitModelImpl) then) =
      __$$UnitModelImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String code,
      @HiveField(2) String name,
      @HiveField(3) int credits,
      @HiveField(4) String semester,
      @HiveField(5) List<String> prerequisites,
      @HiveField(6) bool? isCompleted,
      @HiveField(7) bool? isOfferedThisSemester,
      @HiveField(8) bool? isSpecializationUnit});
}

/// @nodoc
class __$$UnitModelImplCopyWithImpl<$Res>
    extends _$UnitModelCopyWithImpl<$Res, _$UnitModelImpl>
    implements _$$UnitModelImplCopyWith<$Res> {
  __$$UnitModelImplCopyWithImpl(
      _$UnitModelImpl _value, $Res Function(_$UnitModelImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? code = null,
    Object? name = null,
    Object? credits = null,
    Object? semester = null,
    Object? prerequisites = null,
    Object? isCompleted = freezed,
    Object? isOfferedThisSemester = freezed,
    Object? isSpecializationUnit = freezed,
  }) {
    return _then(_$UnitModelImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      code: null == code
          ? _value.code
          : code // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      credits: null == credits
          ? _value.credits
          : credits // ignore: cast_nullable_to_non_nullable
              as int,
      semester: null == semester
          ? _value.semester
          : semester // ignore: cast_nullable_to_non_nullable
              as String,
      prerequisites: null == prerequisites
          ? _value._prerequisites
          : prerequisites // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isCompleted: freezed == isCompleted
          ? _value.isCompleted
          : isCompleted // ignore: cast_nullable_to_non_nullable
              as bool?,
      isOfferedThisSemester: freezed == isOfferedThisSemester
          ? _value.isOfferedThisSemester
          : isOfferedThisSemester // ignore: cast_nullable_to_non_nullable
              as bool?,
      isSpecializationUnit: freezed == isSpecializationUnit
          ? _value.isSpecializationUnit
          : isSpecializationUnit // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$UnitModelImpl implements _UnitModel {
  const _$UnitModelImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.code,
      @HiveField(2) required this.name,
      @HiveField(3) required this.credits,
      @HiveField(4) required this.semester,
      @HiveField(5) required final List<String> prerequisites,
      @HiveField(6) this.isCompleted,
      @HiveField(7) this.isOfferedThisSemester,
      @HiveField(8) this.isSpecializationUnit})
      : _prerequisites = prerequisites;

  factory _$UnitModelImpl.fromJson(Map<String, dynamic> json) =>
      _$$UnitModelImplFromJson(json);

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final String code;
  @override
  @HiveField(2)
  final String name;
  @override
  @HiveField(3)
  final int credits;
  @override
  @HiveField(4)
  final String semester;
  final List<String> _prerequisites;
  @override
  @HiveField(5)
  List<String> get prerequisites {
    if (_prerequisites is EqualUnmodifiableListView) return _prerequisites;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_prerequisites);
  }

  @override
  @HiveField(6)
  final bool? isCompleted;
  @override
  @HiveField(7)
  final bool? isOfferedThisSemester;
  @override
  @HiveField(8)
  final bool? isSpecializationUnit;

  @override
  String toString() {
    return 'UnitModel(id: $id, code: $code, name: $name, credits: $credits, semester: $semester, prerequisites: $prerequisites, isCompleted: $isCompleted, isOfferedThisSemester: $isOfferedThisSemester, isSpecializationUnit: $isSpecializationUnit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnitModelImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.code, code) || other.code == code) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.credits, credits) || other.credits == credits) &&
            (identical(other.semester, semester) ||
                other.semester == semester) &&
            const DeepCollectionEquality()
                .equals(other._prerequisites, _prerequisites) &&
            (identical(other.isCompleted, isCompleted) ||
                other.isCompleted == isCompleted) &&
            (identical(other.isOfferedThisSemester, isOfferedThisSemester) ||
                other.isOfferedThisSemester == isOfferedThisSemester) &&
            (identical(other.isSpecializationUnit, isSpecializationUnit) ||
                other.isSpecializationUnit == isSpecializationUnit));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      code,
      name,
      credits,
      semester,
      const DeepCollectionEquality().hash(_prerequisites),
      isCompleted,
      isOfferedThisSemester,
      isSpecializationUnit);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$UnitModelImplCopyWith<_$UnitModelImpl> get copyWith =>
      __$$UnitModelImplCopyWithImpl<_$UnitModelImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$UnitModelImplToJson(
      this,
    );
  }
}

abstract class _UnitModel implements UnitModel {
  const factory _UnitModel(
      {@HiveField(0) required final String id,
      @HiveField(1) required final String code,
      @HiveField(2) required final String name,
      @HiveField(3) required final int credits,
      @HiveField(4) required final String semester,
      @HiveField(5) required final List<String> prerequisites,
      @HiveField(6) final bool? isCompleted,
      @HiveField(7) final bool? isOfferedThisSemester,
      @HiveField(8) final bool? isSpecializationUnit}) = _$UnitModelImpl;

  factory _UnitModel.fromJson(Map<String, dynamic> json) =
      _$UnitModelImpl.fromJson;

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  String get code;
  @override
  @HiveField(2)
  String get name;
  @override
  @HiveField(3)
  int get credits;
  @override
  @HiveField(4)
  String get semester;
  @override
  @HiveField(5)
  List<String> get prerequisites;
  @override
  @HiveField(6)
  bool? get isCompleted;
  @override
  @HiveField(7)
  bool? get isOfferedThisSemester;
  @override
  @HiveField(8)
  bool? get isSpecializationUnit;
  @override
  @JsonKey(ignore: true)
  _$$UnitModelImplCopyWith<_$UnitModelImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
