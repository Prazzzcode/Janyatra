// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'route.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TransitRoute {
  String get id;
  String get name;
  String get nameNe;
  List<String> get stopIds;
  double get baseFare;
  double get perKmRate;
  String get color;

  /// Create a copy of TransitRoute
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TransitRouteCopyWith<TransitRoute> get copyWith =>
      _$TransitRouteCopyWithImpl<TransitRoute>(
          this as TransitRoute, _$identity);

  /// Serializes this TransitRoute to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TransitRoute &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameNe, nameNe) || other.nameNe == nameNe) &&
            const DeepCollectionEquality().equals(other.stopIds, stopIds) &&
            (identical(other.baseFare, baseFare) ||
                other.baseFare == baseFare) &&
            (identical(other.perKmRate, perKmRate) ||
                other.perKmRate == perKmRate) &&
            (identical(other.color, color) || other.color == color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, nameNe,
      const DeepCollectionEquality().hash(stopIds), baseFare, perKmRate, color);

  @override
  String toString() {
    return 'TransitRoute(id: $id, name: $name, nameNe: $nameNe, stopIds: $stopIds, baseFare: $baseFare, perKmRate: $perKmRate, color: $color)';
  }
}

/// @nodoc
abstract mixin class $TransitRouteCopyWith<$Res> {
  factory $TransitRouteCopyWith(
          TransitRoute value, $Res Function(TransitRoute) _then) =
      _$TransitRouteCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String nameNe,
      List<String> stopIds,
      double baseFare,
      double perKmRate,
      String color});
}

/// @nodoc
class _$TransitRouteCopyWithImpl<$Res> implements $TransitRouteCopyWith<$Res> {
  _$TransitRouteCopyWithImpl(this._self, this._then);

  final TransitRoute _self;
  final $Res Function(TransitRoute) _then;

  /// Create a copy of TransitRoute
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameNe = null,
    Object? stopIds = null,
    Object? baseFare = null,
    Object? perKmRate = null,
    Object? color = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameNe: null == nameNe
          ? _self.nameNe
          : nameNe // ignore: cast_nullable_to_non_nullable
              as String,
      stopIds: null == stopIds
          ? _self.stopIds
          : stopIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      baseFare: null == baseFare
          ? _self.baseFare
          : baseFare // ignore: cast_nullable_to_non_nullable
              as double,
      perKmRate: null == perKmRate
          ? _self.perKmRate
          : perKmRate // ignore: cast_nullable_to_non_nullable
              as double,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [TransitRoute].
extension TransitRoutePatterns on TransitRoute {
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
    TResult Function(_TransitRoute value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TransitRoute() when $default != null:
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
    TResult Function(_TransitRoute value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransitRoute():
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
    TResult? Function(_TransitRoute value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransitRoute() when $default != null:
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
    TResult Function(
            String id,
            String name,
            String nameNe,
            List<String> stopIds,
            double baseFare,
            double perKmRate,
            String color)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TransitRoute() when $default != null:
        return $default(_that.id, _that.name, _that.nameNe, _that.stopIds,
            _that.baseFare, _that.perKmRate, _that.color);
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
    TResult Function(
            String id,
            String name,
            String nameNe,
            List<String> stopIds,
            double baseFare,
            double perKmRate,
            String color)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransitRoute():
        return $default(_that.id, _that.name, _that.nameNe, _that.stopIds,
            _that.baseFare, _that.perKmRate, _that.color);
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
    TResult? Function(
            String id,
            String name,
            String nameNe,
            List<String> stopIds,
            double baseFare,
            double perKmRate,
            String color)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TransitRoute() when $default != null:
        return $default(_that.id, _that.name, _that.nameNe, _that.stopIds,
            _that.baseFare, _that.perKmRate, _that.color);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TransitRoute implements TransitRoute {
  const _TransitRoute(
      {required this.id,
      required this.name,
      required this.nameNe,
      final List<String> stopIds = const <String>[],
      required this.baseFare,
      required this.perKmRate,
      required this.color})
      : _stopIds = stopIds;
  factory _TransitRoute.fromJson(Map<String, dynamic> json) =>
      _$TransitRouteFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String nameNe;
  final List<String> _stopIds;
  @override
  @JsonKey()
  List<String> get stopIds {
    if (_stopIds is EqualUnmodifiableListView) return _stopIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_stopIds);
  }

  @override
  final double baseFare;
  @override
  final double perKmRate;
  @override
  final String color;

  /// Create a copy of TransitRoute
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TransitRouteCopyWith<_TransitRoute> get copyWith =>
      __$TransitRouteCopyWithImpl<_TransitRoute>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TransitRouteToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TransitRoute &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameNe, nameNe) || other.nameNe == nameNe) &&
            const DeepCollectionEquality().equals(other._stopIds, _stopIds) &&
            (identical(other.baseFare, baseFare) ||
                other.baseFare == baseFare) &&
            (identical(other.perKmRate, perKmRate) ||
                other.perKmRate == perKmRate) &&
            (identical(other.color, color) || other.color == color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      name,
      nameNe,
      const DeepCollectionEquality().hash(_stopIds),
      baseFare,
      perKmRate,
      color);

  @override
  String toString() {
    return 'TransitRoute(id: $id, name: $name, nameNe: $nameNe, stopIds: $stopIds, baseFare: $baseFare, perKmRate: $perKmRate, color: $color)';
  }
}

/// @nodoc
abstract mixin class _$TransitRouteCopyWith<$Res>
    implements $TransitRouteCopyWith<$Res> {
  factory _$TransitRouteCopyWith(
          _TransitRoute value, $Res Function(_TransitRoute) _then) =
      __$TransitRouteCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String nameNe,
      List<String> stopIds,
      double baseFare,
      double perKmRate,
      String color});
}

/// @nodoc
class __$TransitRouteCopyWithImpl<$Res>
    implements _$TransitRouteCopyWith<$Res> {
  __$TransitRouteCopyWithImpl(this._self, this._then);

  final _TransitRoute _self;
  final $Res Function(_TransitRoute) _then;

  /// Create a copy of TransitRoute
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameNe = null,
    Object? stopIds = null,
    Object? baseFare = null,
    Object? perKmRate = null,
    Object? color = null,
  }) {
    return _then(_TransitRoute(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      nameNe: null == nameNe
          ? _self.nameNe
          : nameNe // ignore: cast_nullable_to_non_nullable
              as String,
      stopIds: null == stopIds
          ? _self._stopIds
          : stopIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
      baseFare: null == baseFare
          ? _self.baseFare
          : baseFare // ignore: cast_nullable_to_non_nullable
              as double,
      perKmRate: null == perKmRate
          ? _self.perKmRate
          : perKmRate // ignore: cast_nullable_to_non_nullable
              as double,
      color: null == color
          ? _self.color
          : color // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
