// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bus.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Bus {
  String get id;
  String get routeId;
  String get validatorId;
  BusLocation get location;
  BusStatus
      get status; // The validator only writes `lastSeen` on heartbeat, so a bus that has
// published GPS but not yet heartbeated has no value here.
  @NullableTimestampConverter()
  DateTime? get lastSeen;

  /// Create a copy of Bus
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusCopyWith<Bus> get copyWith =>
      _$BusCopyWithImpl<Bus>(this as Bus, _$identity);

  /// Serializes this Bus to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Bus &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.routeId, routeId) || other.routeId == routeId) &&
            (identical(other.validatorId, validatorId) ||
                other.validatorId == validatorId) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.lastSeen, lastSeen) ||
                other.lastSeen == lastSeen));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, routeId, validatorId, location, status, lastSeen);

  @override
  String toString() {
    return 'Bus(id: $id, routeId: $routeId, validatorId: $validatorId, location: $location, status: $status, lastSeen: $lastSeen)';
  }
}

/// @nodoc
abstract mixin class $BusCopyWith<$Res> {
  factory $BusCopyWith(Bus value, $Res Function(Bus) _then) = _$BusCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String routeId,
      String validatorId,
      BusLocation location,
      BusStatus status,
      @NullableTimestampConverter() DateTime? lastSeen});

  $BusLocationCopyWith<$Res> get location;
}

/// @nodoc
class _$BusCopyWithImpl<$Res> implements $BusCopyWith<$Res> {
  _$BusCopyWithImpl(this._self, this._then);

  final Bus _self;
  final $Res Function(Bus) _then;

  /// Create a copy of Bus
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? routeId = null,
    Object? validatorId = null,
    Object? location = null,
    Object? status = null,
    Object? lastSeen = freezed,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routeId: null == routeId
          ? _self.routeId
          : routeId // ignore: cast_nullable_to_non_nullable
              as String,
      validatorId: null == validatorId
          ? _self.validatorId
          : validatorId // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as BusLocation,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as BusStatus,
      lastSeen: freezed == lastSeen
          ? _self.lastSeen
          : lastSeen // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }

  /// Create a copy of Bus
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BusLocationCopyWith<$Res> get location {
    return $BusLocationCopyWith<$Res>(_self.location, (value) {
      return _then(_self.copyWith(location: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Bus].
extension BusPatterns on Bus {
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
    TResult Function(_Bus value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Bus() when $default != null:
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
    TResult Function(_Bus value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Bus():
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
    TResult? Function(_Bus value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Bus() when $default != null:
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
            String routeId,
            String validatorId,
            BusLocation location,
            BusStatus status,
            @NullableTimestampConverter() DateTime? lastSeen)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Bus() when $default != null:
        return $default(_that.id, _that.routeId, _that.validatorId,
            _that.location, _that.status, _that.lastSeen);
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
            String routeId,
            String validatorId,
            BusLocation location,
            BusStatus status,
            @NullableTimestampConverter() DateTime? lastSeen)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Bus():
        return $default(_that.id, _that.routeId, _that.validatorId,
            _that.location, _that.status, _that.lastSeen);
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
            String routeId,
            String validatorId,
            BusLocation location,
            BusStatus status,
            @NullableTimestampConverter() DateTime? lastSeen)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Bus() when $default != null:
        return $default(_that.id, _that.routeId, _that.validatorId,
            _that.location, _that.status, _that.lastSeen);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Bus implements Bus {
  const _Bus(
      {required this.id,
      required this.routeId,
      required this.validatorId,
      required this.location,
      required this.status,
      @NullableTimestampConverter() this.lastSeen});
  factory _Bus.fromJson(Map<String, dynamic> json) => _$BusFromJson(json);

  @override
  final String id;
  @override
  final String routeId;
  @override
  final String validatorId;
  @override
  final BusLocation location;
  @override
  final BusStatus status;
// The validator only writes `lastSeen` on heartbeat, so a bus that has
// published GPS but not yet heartbeated has no value here.
  @override
  @NullableTimestampConverter()
  final DateTime? lastSeen;

  /// Create a copy of Bus
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusCopyWith<_Bus> get copyWith =>
      __$BusCopyWithImpl<_Bus>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Bus &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.routeId, routeId) || other.routeId == routeId) &&
            (identical(other.validatorId, validatorId) ||
                other.validatorId == validatorId) &&
            (identical(other.location, location) ||
                other.location == location) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.lastSeen, lastSeen) ||
                other.lastSeen == lastSeen));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, routeId, validatorId, location, status, lastSeen);

  @override
  String toString() {
    return 'Bus(id: $id, routeId: $routeId, validatorId: $validatorId, location: $location, status: $status, lastSeen: $lastSeen)';
  }
}

/// @nodoc
abstract mixin class _$BusCopyWith<$Res> implements $BusCopyWith<$Res> {
  factory _$BusCopyWith(_Bus value, $Res Function(_Bus) _then) =
      __$BusCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String routeId,
      String validatorId,
      BusLocation location,
      BusStatus status,
      @NullableTimestampConverter() DateTime? lastSeen});

  @override
  $BusLocationCopyWith<$Res> get location;
}

/// @nodoc
class __$BusCopyWithImpl<$Res> implements _$BusCopyWith<$Res> {
  __$BusCopyWithImpl(this._self, this._then);

  final _Bus _self;
  final $Res Function(_Bus) _then;

  /// Create a copy of Bus
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? routeId = null,
    Object? validatorId = null,
    Object? location = null,
    Object? status = null,
    Object? lastSeen = freezed,
  }) {
    return _then(_Bus(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      routeId: null == routeId
          ? _self.routeId
          : routeId // ignore: cast_nullable_to_non_nullable
              as String,
      validatorId: null == validatorId
          ? _self.validatorId
          : validatorId // ignore: cast_nullable_to_non_nullable
              as String,
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as BusLocation,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as BusStatus,
      lastSeen: freezed == lastSeen
          ? _self.lastSeen
          : lastSeen // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }

  /// Create a copy of Bus
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $BusLocationCopyWith<$Res> get location {
    return $BusLocationCopyWith<$Res>(_self.location, (value) {
      return _then(_self.copyWith(location: value));
    });
  }
}

/// @nodoc
mixin _$BusLocation {
  double get lat;
  double get lng;
  double get speed;
  double get bearing;
  @TimestampConverter()
  DateTime get timestamp;

  /// Create a copy of BusLocation
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $BusLocationCopyWith<BusLocation> get copyWith =>
      _$BusLocationCopyWithImpl<BusLocation>(this as BusLocation, _$identity);

  /// Serializes this BusLocation to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BusLocation &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.bearing, bearing) || other.bearing == bearing) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, lat, lng, speed, bearing, timestamp);

  @override
  String toString() {
    return 'BusLocation(lat: $lat, lng: $lng, speed: $speed, bearing: $bearing, timestamp: $timestamp)';
  }
}

/// @nodoc
abstract mixin class $BusLocationCopyWith<$Res> {
  factory $BusLocationCopyWith(
          BusLocation value, $Res Function(BusLocation) _then) =
      _$BusLocationCopyWithImpl;
  @useResult
  $Res call(
      {double lat,
      double lng,
      double speed,
      double bearing,
      @TimestampConverter() DateTime timestamp});
}

/// @nodoc
class _$BusLocationCopyWithImpl<$Res> implements $BusLocationCopyWith<$Res> {
  _$BusLocationCopyWithImpl(this._self, this._then);

  final BusLocation _self;
  final $Res Function(BusLocation) _then;

  /// Create a copy of BusLocation
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? lat = null,
    Object? lng = null,
    Object? speed = null,
    Object? bearing = null,
    Object? timestamp = null,
  }) {
    return _then(_self.copyWith(
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      speed: null == speed
          ? _self.speed
          : speed // ignore: cast_nullable_to_non_nullable
              as double,
      bearing: null == bearing
          ? _self.bearing
          : bearing // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [BusLocation].
extension BusLocationPatterns on BusLocation {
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
    TResult Function(_BusLocation value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusLocation() when $default != null:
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
    TResult Function(_BusLocation value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusLocation():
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
    TResult? Function(_BusLocation value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusLocation() when $default != null:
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
    TResult Function(double lat, double lng, double speed, double bearing,
            @TimestampConverter() DateTime timestamp)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _BusLocation() when $default != null:
        return $default(
            _that.lat, _that.lng, _that.speed, _that.bearing, _that.timestamp);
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
    TResult Function(double lat, double lng, double speed, double bearing,
            @TimestampConverter() DateTime timestamp)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusLocation():
        return $default(
            _that.lat, _that.lng, _that.speed, _that.bearing, _that.timestamp);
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
    TResult? Function(double lat, double lng, double speed, double bearing,
            @TimestampConverter() DateTime timestamp)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _BusLocation() when $default != null:
        return $default(
            _that.lat, _that.lng, _that.speed, _that.bearing, _that.timestamp);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _BusLocation implements BusLocation {
  const _BusLocation(
      {required this.lat,
      required this.lng,
      this.speed = 0,
      this.bearing = 0,
      @TimestampConverter() required this.timestamp});
  factory _BusLocation.fromJson(Map<String, dynamic> json) =>
      _$BusLocationFromJson(json);

  @override
  final double lat;
  @override
  final double lng;
  @override
  @JsonKey()
  final double speed;
  @override
  @JsonKey()
  final double bearing;
  @override
  @TimestampConverter()
  final DateTime timestamp;

  /// Create a copy of BusLocation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$BusLocationCopyWith<_BusLocation> get copyWith =>
      __$BusLocationCopyWithImpl<_BusLocation>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$BusLocationToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _BusLocation &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.bearing, bearing) || other.bearing == bearing) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, lat, lng, speed, bearing, timestamp);

  @override
  String toString() {
    return 'BusLocation(lat: $lat, lng: $lng, speed: $speed, bearing: $bearing, timestamp: $timestamp)';
  }
}

/// @nodoc
abstract mixin class _$BusLocationCopyWith<$Res>
    implements $BusLocationCopyWith<$Res> {
  factory _$BusLocationCopyWith(
          _BusLocation value, $Res Function(_BusLocation) _then) =
      __$BusLocationCopyWithImpl;
  @override
  @useResult
  $Res call(
      {double lat,
      double lng,
      double speed,
      double bearing,
      @TimestampConverter() DateTime timestamp});
}

/// @nodoc
class __$BusLocationCopyWithImpl<$Res> implements _$BusLocationCopyWith<$Res> {
  __$BusLocationCopyWithImpl(this._self, this._then);

  final _BusLocation _self;
  final $Res Function(_BusLocation) _then;

  /// Create a copy of BusLocation
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? lat = null,
    Object? lng = null,
    Object? speed = null,
    Object? bearing = null,
    Object? timestamp = null,
  }) {
    return _then(_BusLocation(
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      speed: null == speed
          ? _self.speed
          : speed // ignore: cast_nullable_to_non_nullable
              as double,
      bearing: null == bearing
          ? _self.bearing
          : bearing // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

// dart format on
