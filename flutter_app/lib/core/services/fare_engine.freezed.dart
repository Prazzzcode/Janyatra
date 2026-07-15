// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fare_engine.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FareResult {
  double get distanceKm;
  double get rawFare;
  double get finalFare;
  double get fareMultiplier;
  double get baseFare;
  double get perKmRate;

  /// Create a copy of FareResult
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FareResultCopyWith<FareResult> get copyWith =>
      _$FareResultCopyWithImpl<FareResult>(this as FareResult, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FareResult &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.rawFare, rawFare) || other.rawFare == rawFare) &&
            (identical(other.finalFare, finalFare) ||
                other.finalFare == finalFare) &&
            (identical(other.fareMultiplier, fareMultiplier) ||
                other.fareMultiplier == fareMultiplier) &&
            (identical(other.baseFare, baseFare) ||
                other.baseFare == baseFare) &&
            (identical(other.perKmRate, perKmRate) ||
                other.perKmRate == perKmRate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, distanceKm, rawFare, finalFare,
      fareMultiplier, baseFare, perKmRate);

  @override
  String toString() {
    return 'FareResult(distanceKm: $distanceKm, rawFare: $rawFare, finalFare: $finalFare, fareMultiplier: $fareMultiplier, baseFare: $baseFare, perKmRate: $perKmRate)';
  }
}

/// @nodoc
abstract mixin class $FareResultCopyWith<$Res> {
  factory $FareResultCopyWith(
          FareResult value, $Res Function(FareResult) _then) =
      _$FareResultCopyWithImpl;
  @useResult
  $Res call(
      {double distanceKm,
      double rawFare,
      double finalFare,
      double fareMultiplier,
      double baseFare,
      double perKmRate});
}

/// @nodoc
class _$FareResultCopyWithImpl<$Res> implements $FareResultCopyWith<$Res> {
  _$FareResultCopyWithImpl(this._self, this._then);

  final FareResult _self;
  final $Res Function(FareResult) _then;

  /// Create a copy of FareResult
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? distanceKm = null,
    Object? rawFare = null,
    Object? finalFare = null,
    Object? fareMultiplier = null,
    Object? baseFare = null,
    Object? perKmRate = null,
  }) {
    return _then(_self.copyWith(
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      rawFare: null == rawFare
          ? _self.rawFare
          : rawFare // ignore: cast_nullable_to_non_nullable
              as double,
      finalFare: null == finalFare
          ? _self.finalFare
          : finalFare // ignore: cast_nullable_to_non_nullable
              as double,
      fareMultiplier: null == fareMultiplier
          ? _self.fareMultiplier
          : fareMultiplier // ignore: cast_nullable_to_non_nullable
              as double,
      baseFare: null == baseFare
          ? _self.baseFare
          : baseFare // ignore: cast_nullable_to_non_nullable
              as double,
      perKmRate: null == perKmRate
          ? _self.perKmRate
          : perKmRate // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [FareResult].
extension FareResultPatterns on FareResult {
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
    TResult Function(_FareResult value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FareResult() when $default != null:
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
    TResult Function(_FareResult value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FareResult():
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
    TResult? Function(_FareResult value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FareResult() when $default != null:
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
    TResult Function(double distanceKm, double rawFare, double finalFare,
            double fareMultiplier, double baseFare, double perKmRate)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FareResult() when $default != null:
        return $default(_that.distanceKm, _that.rawFare, _that.finalFare,
            _that.fareMultiplier, _that.baseFare, _that.perKmRate);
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
    TResult Function(double distanceKm, double rawFare, double finalFare,
            double fareMultiplier, double baseFare, double perKmRate)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FareResult():
        return $default(_that.distanceKm, _that.rawFare, _that.finalFare,
            _that.fareMultiplier, _that.baseFare, _that.perKmRate);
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
    TResult? Function(double distanceKm, double rawFare, double finalFare,
            double fareMultiplier, double baseFare, double perKmRate)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FareResult() when $default != null:
        return $default(_that.distanceKm, _that.rawFare, _that.finalFare,
            _that.fareMultiplier, _that.baseFare, _that.perKmRate);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _FareResult implements FareResult {
  const _FareResult(
      {required this.distanceKm,
      required this.rawFare,
      required this.finalFare,
      required this.fareMultiplier,
      required this.baseFare,
      required this.perKmRate});

  @override
  final double distanceKm;
  @override
  final double rawFare;
  @override
  final double finalFare;
  @override
  final double fareMultiplier;
  @override
  final double baseFare;
  @override
  final double perKmRate;

  /// Create a copy of FareResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FareResultCopyWith<_FareResult> get copyWith =>
      __$FareResultCopyWithImpl<_FareResult>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FareResult &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.rawFare, rawFare) || other.rawFare == rawFare) &&
            (identical(other.finalFare, finalFare) ||
                other.finalFare == finalFare) &&
            (identical(other.fareMultiplier, fareMultiplier) ||
                other.fareMultiplier == fareMultiplier) &&
            (identical(other.baseFare, baseFare) ||
                other.baseFare == baseFare) &&
            (identical(other.perKmRate, perKmRate) ||
                other.perKmRate == perKmRate));
  }

  @override
  int get hashCode => Object.hash(runtimeType, distanceKm, rawFare, finalFare,
      fareMultiplier, baseFare, perKmRate);

  @override
  String toString() {
    return 'FareResult(distanceKm: $distanceKm, rawFare: $rawFare, finalFare: $finalFare, fareMultiplier: $fareMultiplier, baseFare: $baseFare, perKmRate: $perKmRate)';
  }
}

/// @nodoc
abstract mixin class _$FareResultCopyWith<$Res>
    implements $FareResultCopyWith<$Res> {
  factory _$FareResultCopyWith(
          _FareResult value, $Res Function(_FareResult) _then) =
      __$FareResultCopyWithImpl;
  @override
  @useResult
  $Res call(
      {double distanceKm,
      double rawFare,
      double finalFare,
      double fareMultiplier,
      double baseFare,
      double perKmRate});
}

/// @nodoc
class __$FareResultCopyWithImpl<$Res> implements _$FareResultCopyWith<$Res> {
  __$FareResultCopyWithImpl(this._self, this._then);

  final _FareResult _self;
  final $Res Function(_FareResult) _then;

  /// Create a copy of FareResult
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? distanceKm = null,
    Object? rawFare = null,
    Object? finalFare = null,
    Object? fareMultiplier = null,
    Object? baseFare = null,
    Object? perKmRate = null,
  }) {
    return _then(_FareResult(
      distanceKm: null == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double,
      rawFare: null == rawFare
          ? _self.rawFare
          : rawFare // ignore: cast_nullable_to_non_nullable
              as double,
      finalFare: null == finalFare
          ? _self.finalFare
          : finalFare // ignore: cast_nullable_to_non_nullable
              as double,
      fareMultiplier: null == fareMultiplier
          ? _self.fareMultiplier
          : fareMultiplier // ignore: cast_nullable_to_non_nullable
              as double,
      baseFare: null == baseFare
          ? _self.baseFare
          : baseFare // ignore: cast_nullable_to_non_nullable
              as double,
      perKmRate: null == perKmRate
          ? _self.perKmRate
          : perKmRate // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

// dart format on
