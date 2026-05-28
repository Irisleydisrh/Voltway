// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reservation_failures.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ReservationFailure {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReservationFailureCopyWith<$Res> {
  factory $ReservationFailureCopyWith(
          ReservationFailure value, $Res Function(ReservationFailure) then) =
      _$ReservationFailureCopyWithImpl<$Res, ReservationFailure>;
}

/// @nodoc
class _$ReservationFailureCopyWithImpl<$Res, $Val extends ReservationFailure>
    implements $ReservationFailureCopyWith<$Res> {
  _$ReservationFailureCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc
abstract class _$$UnauthorizedImplCopyWith<$Res> {
  factory _$$UnauthorizedImplCopyWith(
          _$UnauthorizedImpl value, $Res Function(_$UnauthorizedImpl) then) =
      __$$UnauthorizedImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$UnauthorizedImplCopyWithImpl<$Res>
    extends _$ReservationFailureCopyWithImpl<$Res, _$UnauthorizedImpl>
    implements _$$UnauthorizedImplCopyWith<$Res> {
  __$$UnauthorizedImplCopyWithImpl(
      _$UnauthorizedImpl _value, $Res Function(_$UnauthorizedImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$UnauthorizedImpl implements _Unauthorized {
  const _$UnauthorizedImpl();

  @override
  String toString() {
    return 'ReservationFailure.unauthorized()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$UnauthorizedImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) {
    return unauthorized();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) {
    return unauthorized?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) {
    if (unauthorized != null) {
      return unauthorized();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) {
    return unauthorized(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) {
    return unauthorized?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) {
    if (unauthorized != null) {
      return unauthorized(this);
    }
    return orElse();
  }
}

abstract class _Unauthorized implements ReservationFailure {
  const factory _Unauthorized() = _$UnauthorizedImpl;
}

/// @nodoc
abstract class _$$StationNotAvailableImplCopyWith<$Res> {
  factory _$$StationNotAvailableImplCopyWith(_$StationNotAvailableImpl value,
          $Res Function(_$StationNotAvailableImpl) then) =
      __$$StationNotAvailableImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$StationNotAvailableImplCopyWithImpl<$Res>
    extends _$ReservationFailureCopyWithImpl<$Res, _$StationNotAvailableImpl>
    implements _$$StationNotAvailableImplCopyWith<$Res> {
  __$$StationNotAvailableImplCopyWithImpl(_$StationNotAvailableImpl _value,
      $Res Function(_$StationNotAvailableImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$StationNotAvailableImpl implements _StationNotAvailable {
  const _$StationNotAvailableImpl();

  @override
  String toString() {
    return 'ReservationFailure.stationNotAvailable()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StationNotAvailableImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) {
    return stationNotAvailable();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) {
    return stationNotAvailable?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) {
    if (stationNotAvailable != null) {
      return stationNotAvailable();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) {
    return stationNotAvailable(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) {
    return stationNotAvailable?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) {
    if (stationNotAvailable != null) {
      return stationNotAvailable(this);
    }
    return orElse();
  }
}

abstract class _StationNotAvailable implements ReservationFailure {
  const factory _StationNotAvailable() = _$StationNotAvailableImpl;
}

/// @nodoc
abstract class _$$MinimumTimeNotMetImplCopyWith<$Res> {
  factory _$$MinimumTimeNotMetImplCopyWith(_$MinimumTimeNotMetImpl value,
          $Res Function(_$MinimumTimeNotMetImpl) then) =
      __$$MinimumTimeNotMetImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$MinimumTimeNotMetImplCopyWithImpl<$Res>
    extends _$ReservationFailureCopyWithImpl<$Res, _$MinimumTimeNotMetImpl>
    implements _$$MinimumTimeNotMetImplCopyWith<$Res> {
  __$$MinimumTimeNotMetImplCopyWithImpl(_$MinimumTimeNotMetImpl _value,
      $Res Function(_$MinimumTimeNotMetImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$MinimumTimeNotMetImpl implements _MinimumTimeNotMet {
  const _$MinimumTimeNotMetImpl();

  @override
  String toString() {
    return 'ReservationFailure.minimumTimeNotMet()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$MinimumTimeNotMetImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) {
    return minimumTimeNotMet();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) {
    return minimumTimeNotMet?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) {
    if (minimumTimeNotMet != null) {
      return minimumTimeNotMet();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) {
    return minimumTimeNotMet(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) {
    return minimumTimeNotMet?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) {
    if (minimumTimeNotMet != null) {
      return minimumTimeNotMet(this);
    }
    return orElse();
  }
}

abstract class _MinimumTimeNotMet implements ReservationFailure {
  const factory _MinimumTimeNotMet() = _$MinimumTimeNotMetImpl;
}

/// @nodoc
abstract class _$$OutsideOperatingHoursImplCopyWith<$Res> {
  factory _$$OutsideOperatingHoursImplCopyWith(
          _$OutsideOperatingHoursImpl value,
          $Res Function(_$OutsideOperatingHoursImpl) then) =
      __$$OutsideOperatingHoursImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$OutsideOperatingHoursImplCopyWithImpl<$Res>
    extends _$ReservationFailureCopyWithImpl<$Res, _$OutsideOperatingHoursImpl>
    implements _$$OutsideOperatingHoursImplCopyWith<$Res> {
  __$$OutsideOperatingHoursImplCopyWithImpl(_$OutsideOperatingHoursImpl _value,
      $Res Function(_$OutsideOperatingHoursImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$OutsideOperatingHoursImpl implements _OutsideOperatingHours {
  const _$OutsideOperatingHoursImpl();

  @override
  String toString() {
    return 'ReservationFailure.outsideOperatingHours()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OutsideOperatingHoursImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) {
    return outsideOperatingHours();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) {
    return outsideOperatingHours?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) {
    if (outsideOperatingHours != null) {
      return outsideOperatingHours();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) {
    return outsideOperatingHours(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) {
    return outsideOperatingHours?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) {
    if (outsideOperatingHours != null) {
      return outsideOperatingHours(this);
    }
    return orElse();
  }
}

abstract class _OutsideOperatingHours implements ReservationFailure {
  const factory _OutsideOperatingHours() = _$OutsideOperatingHoursImpl;
}

/// @nodoc
abstract class _$$TimeSlotConflictImplCopyWith<$Res> {
  factory _$$TimeSlotConflictImplCopyWith(_$TimeSlotConflictImpl value,
          $Res Function(_$TimeSlotConflictImpl) then) =
      __$$TimeSlotConflictImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$TimeSlotConflictImplCopyWithImpl<$Res>
    extends _$ReservationFailureCopyWithImpl<$Res, _$TimeSlotConflictImpl>
    implements _$$TimeSlotConflictImplCopyWith<$Res> {
  __$$TimeSlotConflictImplCopyWithImpl(_$TimeSlotConflictImpl _value,
      $Res Function(_$TimeSlotConflictImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
}

/// @nodoc

class _$TimeSlotConflictImpl implements _TimeSlotConflict {
  const _$TimeSlotConflictImpl();

  @override
  String toString() {
    return 'ReservationFailure.timeSlotConflict()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$TimeSlotConflictImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) {
    return timeSlotConflict();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) {
    return timeSlotConflict?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) {
    if (timeSlotConflict != null) {
      return timeSlotConflict();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) {
    return timeSlotConflict(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) {
    return timeSlotConflict?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) {
    if (timeSlotConflict != null) {
      return timeSlotConflict(this);
    }
    return orElse();
  }
}

abstract class _TimeSlotConflict implements ReservationFailure {
  const factory _TimeSlotConflict() = _$TimeSlotConflictImpl;
}

/// @nodoc
abstract class _$$ServerErrorImplCopyWith<$Res> {
  factory _$$ServerErrorImplCopyWith(
          _$ServerErrorImpl value, $Res Function(_$ServerErrorImpl) then) =
      __$$ServerErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$ServerErrorImplCopyWithImpl<$Res>
    extends _$ReservationFailureCopyWithImpl<$Res, _$ServerErrorImpl>
    implements _$$ServerErrorImplCopyWith<$Res> {
  __$$ServerErrorImplCopyWithImpl(
      _$ServerErrorImpl _value, $Res Function(_$ServerErrorImpl) _then)
      : super(_value, _then);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$ServerErrorImpl(
      null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ServerErrorImpl implements _ServerError {
  const _$ServerErrorImpl(this.message);

  @override
  final String message;

  @override
  String toString() {
    return 'ReservationFailure.serverError(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServerErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServerErrorImplCopyWith<_$ServerErrorImpl> get copyWith =>
      __$$ServerErrorImplCopyWithImpl<_$ServerErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() unauthorized,
    required TResult Function() stationNotAvailable,
    required TResult Function() minimumTimeNotMet,
    required TResult Function() outsideOperatingHours,
    required TResult Function() timeSlotConflict,
    required TResult Function(String message) serverError,
  }) {
    return serverError(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? unauthorized,
    TResult? Function()? stationNotAvailable,
    TResult? Function()? minimumTimeNotMet,
    TResult? Function()? outsideOperatingHours,
    TResult? Function()? timeSlotConflict,
    TResult? Function(String message)? serverError,
  }) {
    return serverError?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? unauthorized,
    TResult Function()? stationNotAvailable,
    TResult Function()? minimumTimeNotMet,
    TResult Function()? outsideOperatingHours,
    TResult Function()? timeSlotConflict,
    TResult Function(String message)? serverError,
    required TResult orElse(),
  }) {
    if (serverError != null) {
      return serverError(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Unauthorized value) unauthorized,
    required TResult Function(_StationNotAvailable value) stationNotAvailable,
    required TResult Function(_MinimumTimeNotMet value) minimumTimeNotMet,
    required TResult Function(_OutsideOperatingHours value)
        outsideOperatingHours,
    required TResult Function(_TimeSlotConflict value) timeSlotConflict,
    required TResult Function(_ServerError value) serverError,
  }) {
    return serverError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Unauthorized value)? unauthorized,
    TResult? Function(_StationNotAvailable value)? stationNotAvailable,
    TResult? Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult? Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult? Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult? Function(_ServerError value)? serverError,
  }) {
    return serverError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Unauthorized value)? unauthorized,
    TResult Function(_StationNotAvailable value)? stationNotAvailable,
    TResult Function(_MinimumTimeNotMet value)? minimumTimeNotMet,
    TResult Function(_OutsideOperatingHours value)? outsideOperatingHours,
    TResult Function(_TimeSlotConflict value)? timeSlotConflict,
    TResult Function(_ServerError value)? serverError,
    required TResult orElse(),
  }) {
    if (serverError != null) {
      return serverError(this);
    }
    return orElse();
  }
}

abstract class _ServerError implements ReservationFailure {
  const factory _ServerError(final String message) = _$ServerErrorImpl;

  String get message;

  /// Create a copy of ReservationFailure
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServerErrorImplCopyWith<_$ServerErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
