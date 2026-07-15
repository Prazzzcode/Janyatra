// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Stop {
  String get id;
  String get name;
  String get nameNe;
  double get lat;
  double get lng;
  String get zone;
  List<String> get routeIds;

  /// Create a copy of Stop
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StopCopyWith<Stop> get copyWith =>
      _$StopCopyWithImpl<Stop>(this as Stop, _$identity);

  /// Serializes this Stop to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Stop &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameNe, nameNe) || other.nameNe == nameNe) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.zone, zone) || other.zone == zone) &&
            const DeepCollectionEquality().equals(other.routeIds, routeIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, nameNe, lat, lng, zone,
      const DeepCollectionEquality().hash(routeIds));

  @override
  String toString() {
    return 'Stop(id: $id, name: $name, nameNe: $nameNe, lat: $lat, lng: $lng, zone: $zone, routeIds: $routeIds)';
  }
}

/// @nodoc
abstract mixin class $StopCopyWith<$Res> {
  factory $StopCopyWith(Stop value, $Res Function(Stop) _then) =
      _$StopCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String name,
      String nameNe,
      double lat,
      double lng,
      String zone,
      List<String> routeIds});
}

/// @nodoc
class _$StopCopyWithImpl<$Res> implements $StopCopyWith<$Res> {
  _$StopCopyWithImpl(this._self, this._then);

  final Stop _self;
  final $Res Function(Stop) _then;

  /// Create a copy of Stop
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameNe = null,
    Object? lat = null,
    Object? lng = null,
    Object? zone = null,
    Object? routeIds = null,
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
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      zone: null == zone
          ? _self.zone
          : zone // ignore: cast_nullable_to_non_nullable
              as String,
      routeIds: null == routeIds
          ? _self.routeIds
          : routeIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [Stop].
extension StopPatterns on Stop {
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
    TResult Function(_Stop value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Stop() when $default != null:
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
    TResult Function(_Stop value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Stop():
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
    TResult? Function(_Stop value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Stop() when $default != null:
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
    TResult Function(String id, String name, String nameNe, double lat,
            double lng, String zone, List<String> routeIds)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Stop() when $default != null:
        return $default(_that.id, _that.name, _that.nameNe, _that.lat,
            _that.lng, _that.zone, _that.routeIds);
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
    TResult Function(String id, String name, String nameNe, double lat,
            double lng, String zone, List<String> routeIds)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Stop():
        return $default(_that.id, _that.name, _that.nameNe, _that.lat,
            _that.lng, _that.zone, _that.routeIds);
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
    TResult? Function(String id, String name, String nameNe, double lat,
            double lng, String zone, List<String> routeIds)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Stop() when $default != null:
        return $default(_that.id, _that.name, _that.nameNe, _that.lat,
            _that.lng, _that.zone, _that.routeIds);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Stop implements Stop {
  const _Stop(
      {required this.id,
      required this.name,
      required this.nameNe,
      required this.lat,
      required this.lng,
      required this.zone,
      final List<String> routeIds = const <String>[]})
      : _routeIds = routeIds;
  factory _Stop.fromJson(Map<String, dynamic> json) => _$StopFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String nameNe;
  @override
  final double lat;
  @override
  final double lng;
  @override
  final String zone;
  final List<String> _routeIds;
  @override
  @JsonKey()
  List<String> get routeIds {
    if (_routeIds is EqualUnmodifiableListView) return _routeIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_routeIds);
  }

  /// Create a copy of Stop
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$StopCopyWith<_Stop> get copyWith =>
      __$StopCopyWithImpl<_Stop>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$StopToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Stop &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nameNe, nameNe) || other.nameNe == nameNe) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.zone, zone) || other.zone == zone) &&
            const DeepCollectionEquality().equals(other._routeIds, _routeIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, name, nameNe, lat, lng, zone,
      const DeepCollectionEquality().hash(_routeIds));

  @override
  String toString() {
    return 'Stop(id: $id, name: $name, nameNe: $nameNe, lat: $lat, lng: $lng, zone: $zone, routeIds: $routeIds)';
  }
}

/// @nodoc
abstract mixin class _$StopCopyWith<$Res> implements $StopCopyWith<$Res> {
  factory _$StopCopyWith(_Stop value, $Res Function(_Stop) _then) =
      __$StopCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String name,
      String nameNe,
      double lat,
      double lng,
      String zone,
      List<String> routeIds});
}

/// @nodoc
class __$StopCopyWithImpl<$Res> implements _$StopCopyWith<$Res> {
  __$StopCopyWithImpl(this._self, this._then);

  final _Stop _self;
  final $Res Function(_Stop) _then;

  /// Create a copy of Stop
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? nameNe = null,
    Object? lat = null,
    Object? lng = null,
    Object? zone = null,
    Object? routeIds = null,
  }) {
    return _then(_Stop(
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
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      zone: null == zone
          ? _self.zone
          : zone // ignore: cast_nullable_to_non_nullable
              as String,
      routeIds: null == routeIds
          ? _self._routeIds
          : routeIds // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
