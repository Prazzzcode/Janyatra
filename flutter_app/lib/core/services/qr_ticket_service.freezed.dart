// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'qr_ticket_service.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ValidationResult {
  bool get valid;
  String? get reason;
  String? get cardUid;
  String? get userId;
  DateTime? get expiresAt;

  /// Create a copy of ValidationResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ValidationResultCopyWith<ValidationResult> get copyWith =>
      _$ValidationResultCopyWithImpl<ValidationResult>(
          this as ValidationResult, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ValidationResult &&
            (identical(other.valid, valid) || other.valid == valid) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.cardUid, cardUid) || other.cardUid == cardUid) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, valid, reason, cardUid, userId, expiresAt);

  @override
  String toString() {
    return 'ValidationResult(valid: $valid, reason: $reason, cardUid: $cardUid, userId: $userId, expiresAt: $expiresAt)';
  }
}

/// @nodoc
abstract mixin class $ValidationResultCopyWith<$Res> {
  factory $ValidationResultCopyWith(
          ValidationResult value, $Res Function(ValidationResult) _then) =
      _$ValidationResultCopyWithImpl;
  @useResult
  $Res call(
      {bool valid,
      String? reason,
      String? cardUid,
      String? userId,
      DateTime? expiresAt});
}

/// @nodoc
class _$ValidationResultCopyWithImpl<$Res>
    implements $ValidationResultCopyWith<$Res> {
  _$ValidationResultCopyWithImpl(this._self, this._then);

  final ValidationResult _self;
  final $Res Function(ValidationResult) _then;

  /// Create a copy of ValidationResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? valid = null,
    Object? reason = freezed,
    Object? cardUid = freezed,
    Object? userId = freezed,
    Object? expiresAt = freezed,
  }) {
    return _then(_self.copyWith(
      valid: null == valid
          ? _self.valid
          : valid // ignore: cast_nullable_to_non_nullable
              as bool,
      reason: freezed == reason
          ? _self.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String?,
      cardUid: freezed == cardUid
          ? _self.cardUid
          : cardUid // ignore: cast_nullable_to_non_nullable
              as String?,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      expiresAt: freezed == expiresAt
          ? _self.expiresAt
          : expiresAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// Adds pattern-matching-related methods to [ValidationResult].
extension ValidationResultPatterns on ValidationResult {
  /// A variant of `map` that fallback to returning `orElse`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_ValidationResult value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ValidationResult() when $default != null:
        return $default(_that);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// Callbacks receives the raw object, upcasted.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case final Subclass2 value:
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_ValidationResult value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ValidationResult():
        return $default(_that);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `map` that fallback to returning `null`.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case final Subclass value:
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_ValidationResult value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ValidationResult() when $default != null:
        return $default(_that);
      case _:
        return null;
    }
  }

  /// A variant of `when` that fallback to an `orElse` callback.
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return orElse();
  /// }
  /// ```

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(bool valid, String? reason, String? cardUid,
            String? userId, DateTime? expiresAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ValidationResult() when $default != null:
        return $default(_that.valid, _that.reason, _that.cardUid, _that.userId,
            _that.expiresAt);
      case _:
        return orElse();
    }
  }

  /// A `switch`-like method, using callbacks.
  ///
  /// As opposed to `map`, this offers destructuring.
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case Subclass2(:final field2):
  ///     return ...;
  /// }
  /// ```

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(bool valid, String? reason, String? cardUid,
            String? userId, DateTime? expiresAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ValidationResult():
        return $default(_that.valid, _that.reason, _that.cardUid, _that.userId,
            _that.expiresAt);
      case _:
        throw StateError('Unexpected subclass');
    }
  }

  /// A variant of `when` that fallback to returning `null`
  ///
  /// It is equivalent to doing:
  /// ```dart
  /// switch (sealedClass) {
  ///   case Subclass(:final field):
  ///     return ...;
  ///   case _:
  ///     return null;
  /// }
  /// ```

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(bool valid, String? reason, String? cardUid,
            String? userId, DateTime? expiresAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ValidationResult() when $default != null:
        return $default(_that.valid, _that.reason, _that.cardUid, _that.userId,
            _that.expiresAt);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _ValidationResult implements ValidationResult {
  const _ValidationResult(
      {required this.valid,
      this.reason,
      this.cardUid,
      this.userId,
      this.expiresAt});

  @override
  final bool valid;
  @override
  final String? reason;
  @override
  final String? cardUid;
  @override
  final String? userId;
  @override
  final DateTime? expiresAt;

  /// Create a copy of ValidationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ValidationResultCopyWith<_ValidationResult> get copyWith =>
      __$ValidationResultCopyWithImpl<_ValidationResult>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ValidationResult &&
            (identical(other.valid, valid) || other.valid == valid) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.cardUid, cardUid) || other.cardUid == cardUid) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, valid, reason, cardUid, userId, expiresAt);

  @override
  String toString() {
    return 'ValidationResult(valid: $valid, reason: $reason, cardUid: $cardUid, userId: $userId, expiresAt: $expiresAt)';
  }
}

/// @nodoc
abstract mixin class _$ValidationResultCopyWith<$Res>
    implements $ValidationResultCopyWith<$Res> {
  factory _$ValidationResultCopyWith(
          _ValidationResult value, $Res Function(_ValidationResult) _then) =
      __$ValidationResultCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool valid,
      String? reason,
      String? cardUid,
      String? userId,
      DateTime? expiresAt});
}

/// @nodoc
class __$ValidationResultCopyWithImpl<$Res>
    implements _$ValidationResultCopyWith<$Res> {
  __$ValidationResultCopyWithImpl(this._self, this._then);

  final _ValidationResult _self;
  final $Res Function(_ValidationResult) _then;

  /// Create a copy of ValidationResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? valid = null,
    Object? reason = freezed,
    Object? cardUid = freezed,
    Object? userId = freezed,
    Object? expiresAt = freezed,
  }) {
    return _then(_ValidationResult(
      valid: null == valid
          ? _self.valid
          : valid // ignore: cast_nullable_to_non_nullable
              as bool,
      reason: freezed == reason
          ? _self.reason
          : reason // ignore: cast_nullable_to_non_nullable
              as String?,
      cardUid: freezed == cardUid
          ? _self.cardUid
          : cardUid // ignore: cast_nullable_to_non_nullable
              as String?,
      userId: freezed == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String?,
      expiresAt: freezed == expiresAt
          ? _self.expiresAt
          : expiresAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

// dart format on
