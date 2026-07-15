// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Trip {
  String get id;
  String get userId;
  String get cardUid;
  String get busId;
  TapEvent get tapIn;
  TapEvent? get tapOut;
  double? get distanceKm;
  double? get fare;
  TripStatus get status;
  @TimestampConverter()
  DateTime get createdAt;
  @NullableTimestampConverter()
  DateTime? get completedAt;

  /// The passenger never tapped out; the exit stop was inferred from the
  /// bus's GPS trail, so the fare is a best estimate rather than a measurement.
  bool get exitEstimated;

  /// Paid with emergency credit because the balance could not cover the fare.
  double get creditUsed;

  /// Anti-fraud findings, e.g. 'missing_tap_out', 'rapid_retap',
  /// 'card_shared'. Empty on a clean trip.
  List<String> get flags;

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TripCopyWith<Trip> get copyWith =>
      _$TripCopyWithImpl<Trip>(this as Trip, _$identity);

  /// Serializes this Trip to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Trip &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.cardUid, cardUid) || other.cardUid == cardUid) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.tapIn, tapIn) || other.tapIn == tapIn) &&
            (identical(other.tapOut, tapOut) || other.tapOut == tapOut) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.fare, fare) || other.fare == fare) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.exitEstimated, exitEstimated) ||
                other.exitEstimated == exitEstimated) &&
            (identical(other.creditUsed, creditUsed) ||
                other.creditUsed == creditUsed) &&
            const DeepCollectionEquality().equals(other.flags, flags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      cardUid,
      busId,
      tapIn,
      tapOut,
      distanceKm,
      fare,
      status,
      createdAt,
      completedAt,
      exitEstimated,
      creditUsed,
      const DeepCollectionEquality().hash(flags));

  @override
  String toString() {
    return 'Trip(id: $id, userId: $userId, cardUid: $cardUid, busId: $busId, tapIn: $tapIn, tapOut: $tapOut, distanceKm: $distanceKm, fare: $fare, status: $status, createdAt: $createdAt, completedAt: $completedAt, exitEstimated: $exitEstimated, creditUsed: $creditUsed, flags: $flags)';
  }
}

/// @nodoc
abstract mixin class $TripCopyWith<$Res> {
  factory $TripCopyWith(Trip value, $Res Function(Trip) _then) =
      _$TripCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String userId,
      String cardUid,
      String busId,
      TapEvent tapIn,
      TapEvent? tapOut,
      double? distanceKm,
      double? fare,
      TripStatus status,
      @TimestampConverter() DateTime createdAt,
      @NullableTimestampConverter() DateTime? completedAt,
      bool exitEstimated,
      double creditUsed,
      List<String> flags});

  $TapEventCopyWith<$Res> get tapIn;
  $TapEventCopyWith<$Res>? get tapOut;
}

/// @nodoc
class _$TripCopyWithImpl<$Res> implements $TripCopyWith<$Res> {
  _$TripCopyWithImpl(this._self, this._then);

  final Trip _self;
  final $Res Function(Trip) _then;

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? cardUid = null,
    Object? busId = null,
    Object? tapIn = null,
    Object? tapOut = freezed,
    Object? distanceKm = freezed,
    Object? fare = freezed,
    Object? status = null,
    Object? createdAt = null,
    Object? completedAt = freezed,
    Object? exitEstimated = null,
    Object? creditUsed = null,
    Object? flags = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      cardUid: null == cardUid
          ? _self.cardUid
          : cardUid // ignore: cast_nullable_to_non_nullable
              as String,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      tapIn: null == tapIn
          ? _self.tapIn
          : tapIn // ignore: cast_nullable_to_non_nullable
              as TapEvent,
      tapOut: freezed == tapOut
          ? _self.tapOut
          : tapOut // ignore: cast_nullable_to_non_nullable
              as TapEvent?,
      distanceKm: freezed == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double?,
      fare: freezed == fare
          ? _self.fare
          : fare // ignore: cast_nullable_to_non_nullable
              as double?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as TripStatus,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: freezed == completedAt
          ? _self.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      exitEstimated: null == exitEstimated
          ? _self.exitEstimated
          : exitEstimated // ignore: cast_nullable_to_non_nullable
              as bool,
      creditUsed: null == creditUsed
          ? _self.creditUsed
          : creditUsed // ignore: cast_nullable_to_non_nullable
              as double,
      flags: null == flags
          ? _self.flags
          : flags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TapEventCopyWith<$Res> get tapIn {
    return $TapEventCopyWith<$Res>(_self.tapIn, (value) {
      return _then(_self.copyWith(tapIn: value));
    });
  }

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TapEventCopyWith<$Res>? get tapOut {
    if (_self.tapOut == null) {
      return null;
    }

    return $TapEventCopyWith<$Res>(_self.tapOut!, (value) {
      return _then(_self.copyWith(tapOut: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Trip].
extension TripPatterns on Trip {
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
    TResult Function(_Trip value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Trip() when $default != null:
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
    TResult Function(_Trip value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Trip():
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
    TResult? Function(_Trip value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Trip() when $default != null:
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
            String userId,
            String cardUid,
            String busId,
            TapEvent tapIn,
            TapEvent? tapOut,
            double? distanceKm,
            double? fare,
            TripStatus status,
            @TimestampConverter() DateTime createdAt,
            @NullableTimestampConverter() DateTime? completedAt,
            bool exitEstimated,
            double creditUsed,
            List<String> flags)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Trip() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.cardUid,
            _that.busId,
            _that.tapIn,
            _that.tapOut,
            _that.distanceKm,
            _that.fare,
            _that.status,
            _that.createdAt,
            _that.completedAt,
            _that.exitEstimated,
            _that.creditUsed,
            _that.flags);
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
            String userId,
            String cardUid,
            String busId,
            TapEvent tapIn,
            TapEvent? tapOut,
            double? distanceKm,
            double? fare,
            TripStatus status,
            @TimestampConverter() DateTime createdAt,
            @NullableTimestampConverter() DateTime? completedAt,
            bool exitEstimated,
            double creditUsed,
            List<String> flags)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Trip():
        return $default(
            _that.id,
            _that.userId,
            _that.cardUid,
            _that.busId,
            _that.tapIn,
            _that.tapOut,
            _that.distanceKm,
            _that.fare,
            _that.status,
            _that.createdAt,
            _that.completedAt,
            _that.exitEstimated,
            _that.creditUsed,
            _that.flags);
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
            String userId,
            String cardUid,
            String busId,
            TapEvent tapIn,
            TapEvent? tapOut,
            double? distanceKm,
            double? fare,
            TripStatus status,
            @TimestampConverter() DateTime createdAt,
            @NullableTimestampConverter() DateTime? completedAt,
            bool exitEstimated,
            double creditUsed,
            List<String> flags)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Trip() when $default != null:
        return $default(
            _that.id,
            _that.userId,
            _that.cardUid,
            _that.busId,
            _that.tapIn,
            _that.tapOut,
            _that.distanceKm,
            _that.fare,
            _that.status,
            _that.createdAt,
            _that.completedAt,
            _that.exitEstimated,
            _that.creditUsed,
            _that.flags);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Trip implements Trip {
  const _Trip(
      {required this.id,
      required this.userId,
      required this.cardUid,
      required this.busId,
      required this.tapIn,
      this.tapOut,
      this.distanceKm,
      this.fare,
      required this.status,
      @TimestampConverter() required this.createdAt,
      @NullableTimestampConverter() this.completedAt,
      this.exitEstimated = false,
      this.creditUsed = 0,
      final List<String> flags = const <String>[]})
      : _flags = flags;
  factory _Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);

  @override
  final String id;
  @override
  final String userId;
  @override
  final String cardUid;
  @override
  final String busId;
  @override
  final TapEvent tapIn;
  @override
  final TapEvent? tapOut;
  @override
  final double? distanceKm;
  @override
  final double? fare;
  @override
  final TripStatus status;
  @override
  @TimestampConverter()
  final DateTime createdAt;
  @override
  @NullableTimestampConverter()
  final DateTime? completedAt;

  /// The passenger never tapped out; the exit stop was inferred from the
  /// bus's GPS trail, so the fare is a best estimate rather than a measurement.
  @override
  @JsonKey()
  final bool exitEstimated;

  /// Paid with emergency credit because the balance could not cover the fare.
  @override
  @JsonKey()
  final double creditUsed;

  /// Anti-fraud findings, e.g. 'missing_tap_out', 'rapid_retap',
  /// 'card_shared'. Empty on a clean trip.
  final List<String> _flags;

  /// Anti-fraud findings, e.g. 'missing_tap_out', 'rapid_retap',
  /// 'card_shared'. Empty on a clean trip.
  @override
  @JsonKey()
  List<String> get flags {
    if (_flags is EqualUnmodifiableListView) return _flags;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_flags);
  }

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TripCopyWith<_Trip> get copyWith =>
      __$TripCopyWithImpl<_Trip>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TripToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Trip &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.userId, userId) || other.userId == userId) &&
            (identical(other.cardUid, cardUid) || other.cardUid == cardUid) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.tapIn, tapIn) || other.tapIn == tapIn) &&
            (identical(other.tapOut, tapOut) || other.tapOut == tapOut) &&
            (identical(other.distanceKm, distanceKm) ||
                other.distanceKm == distanceKm) &&
            (identical(other.fare, fare) || other.fare == fare) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.completedAt, completedAt) ||
                other.completedAt == completedAt) &&
            (identical(other.exitEstimated, exitEstimated) ||
                other.exitEstimated == exitEstimated) &&
            (identical(other.creditUsed, creditUsed) ||
                other.creditUsed == creditUsed) &&
            const DeepCollectionEquality().equals(other._flags, _flags));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      userId,
      cardUid,
      busId,
      tapIn,
      tapOut,
      distanceKm,
      fare,
      status,
      createdAt,
      completedAt,
      exitEstimated,
      creditUsed,
      const DeepCollectionEquality().hash(_flags));

  @override
  String toString() {
    return 'Trip(id: $id, userId: $userId, cardUid: $cardUid, busId: $busId, tapIn: $tapIn, tapOut: $tapOut, distanceKm: $distanceKm, fare: $fare, status: $status, createdAt: $createdAt, completedAt: $completedAt, exitEstimated: $exitEstimated, creditUsed: $creditUsed, flags: $flags)';
  }
}

/// @nodoc
abstract mixin class _$TripCopyWith<$Res> implements $TripCopyWith<$Res> {
  factory _$TripCopyWith(_Trip value, $Res Function(_Trip) _then) =
      __$TripCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String userId,
      String cardUid,
      String busId,
      TapEvent tapIn,
      TapEvent? tapOut,
      double? distanceKm,
      double? fare,
      TripStatus status,
      @TimestampConverter() DateTime createdAt,
      @NullableTimestampConverter() DateTime? completedAt,
      bool exitEstimated,
      double creditUsed,
      List<String> flags});

  @override
  $TapEventCopyWith<$Res> get tapIn;
  @override
  $TapEventCopyWith<$Res>? get tapOut;
}

/// @nodoc
class __$TripCopyWithImpl<$Res> implements _$TripCopyWith<$Res> {
  __$TripCopyWithImpl(this._self, this._then);

  final _Trip _self;
  final $Res Function(_Trip) _then;

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? userId = null,
    Object? cardUid = null,
    Object? busId = null,
    Object? tapIn = null,
    Object? tapOut = freezed,
    Object? distanceKm = freezed,
    Object? fare = freezed,
    Object? status = null,
    Object? createdAt = null,
    Object? completedAt = freezed,
    Object? exitEstimated = null,
    Object? creditUsed = null,
    Object? flags = null,
  }) {
    return _then(_Trip(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      userId: null == userId
          ? _self.userId
          : userId // ignore: cast_nullable_to_non_nullable
              as String,
      cardUid: null == cardUid
          ? _self.cardUid
          : cardUid // ignore: cast_nullable_to_non_nullable
              as String,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      tapIn: null == tapIn
          ? _self.tapIn
          : tapIn // ignore: cast_nullable_to_non_nullable
              as TapEvent,
      tapOut: freezed == tapOut
          ? _self.tapOut
          : tapOut // ignore: cast_nullable_to_non_nullable
              as TapEvent?,
      distanceKm: freezed == distanceKm
          ? _self.distanceKm
          : distanceKm // ignore: cast_nullable_to_non_nullable
              as double?,
      fare: freezed == fare
          ? _self.fare
          : fare // ignore: cast_nullable_to_non_nullable
              as double?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as TripStatus,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      completedAt: freezed == completedAt
          ? _self.completedAt
          : completedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      exitEstimated: null == exitEstimated
          ? _self.exitEstimated
          : exitEstimated // ignore: cast_nullable_to_non_nullable
              as bool,
      creditUsed: null == creditUsed
          ? _self.creditUsed
          : creditUsed // ignore: cast_nullable_to_non_nullable
              as double,
      flags: null == flags
          ? _self._flags
          : flags // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TapEventCopyWith<$Res> get tapIn {
    return $TapEventCopyWith<$Res>(_self.tapIn, (value) {
      return _then(_self.copyWith(tapIn: value));
    });
  }

  /// Create a copy of Trip
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TapEventCopyWith<$Res>? get tapOut {
    if (_self.tapOut == null) {
      return null;
    }

    return $TapEventCopyWith<$Res>(_self.tapOut!, (value) {
      return _then(_self.copyWith(tapOut: value));
    });
  }
}

/// @nodoc
mixin _$TapEvent {
  String get stopId;
  String get stopName;
  String get stopNameNe;
  double get lat;
  double get lng;
  @TimestampConverter()
  DateTime get timestamp;

  /// Create a copy of TapEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TapEventCopyWith<TapEvent> get copyWith =>
      _$TapEventCopyWithImpl<TapEvent>(this as TapEvent, _$identity);

  /// Serializes this TapEvent to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TapEvent &&
            (identical(other.stopId, stopId) || other.stopId == stopId) &&
            (identical(other.stopName, stopName) ||
                other.stopName == stopName) &&
            (identical(other.stopNameNe, stopNameNe) ||
                other.stopNameNe == stopNameNe) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, stopId, stopName, stopNameNe, lat, lng, timestamp);

  @override
  String toString() {
    return 'TapEvent(stopId: $stopId, stopName: $stopName, stopNameNe: $stopNameNe, lat: $lat, lng: $lng, timestamp: $timestamp)';
  }
}

/// @nodoc
abstract mixin class $TapEventCopyWith<$Res> {
  factory $TapEventCopyWith(TapEvent value, $Res Function(TapEvent) _then) =
      _$TapEventCopyWithImpl;
  @useResult
  $Res call(
      {String stopId,
      String stopName,
      String stopNameNe,
      double lat,
      double lng,
      @TimestampConverter() DateTime timestamp});
}

/// @nodoc
class _$TapEventCopyWithImpl<$Res> implements $TapEventCopyWith<$Res> {
  _$TapEventCopyWithImpl(this._self, this._then);

  final TapEvent _self;
  final $Res Function(TapEvent) _then;

  /// Create a copy of TapEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? stopId = null,
    Object? stopName = null,
    Object? stopNameNe = null,
    Object? lat = null,
    Object? lng = null,
    Object? timestamp = null,
  }) {
    return _then(_self.copyWith(
      stopId: null == stopId
          ? _self.stopId
          : stopId // ignore: cast_nullable_to_non_nullable
              as String,
      stopName: null == stopName
          ? _self.stopName
          : stopName // ignore: cast_nullable_to_non_nullable
              as String,
      stopNameNe: null == stopNameNe
          ? _self.stopNameNe
          : stopNameNe // ignore: cast_nullable_to_non_nullable
              as String,
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// Adds pattern-matching-related methods to [TapEvent].
extension TapEventPatterns on TapEvent {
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
    TResult Function(_TapEvent value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TapEvent() when $default != null:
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
    TResult Function(_TapEvent value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TapEvent():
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
    TResult? Function(_TapEvent value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TapEvent() when $default != null:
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
    TResult Function(String stopId, String stopName, String stopNameNe,
            double lat, double lng, @TimestampConverter() DateTime timestamp)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TapEvent() when $default != null:
        return $default(_that.stopId, _that.stopName, _that.stopNameNe,
            _that.lat, _that.lng, _that.timestamp);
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
    TResult Function(String stopId, String stopName, String stopNameNe,
            double lat, double lng, @TimestampConverter() DateTime timestamp)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TapEvent():
        return $default(_that.stopId, _that.stopName, _that.stopNameNe,
            _that.lat, _that.lng, _that.timestamp);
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
    TResult? Function(String stopId, String stopName, String stopNameNe,
            double lat, double lng, @TimestampConverter() DateTime timestamp)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TapEvent() when $default != null:
        return $default(_that.stopId, _that.stopName, _that.stopNameNe,
            _that.lat, _that.lng, _that.timestamp);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TapEvent implements TapEvent {
  const _TapEvent(
      {required this.stopId,
      required this.stopName,
      required this.stopNameNe,
      required this.lat,
      required this.lng,
      @TimestampConverter() required this.timestamp});
  factory _TapEvent.fromJson(Map<String, dynamic> json) =>
      _$TapEventFromJson(json);

  @override
  final String stopId;
  @override
  final String stopName;
  @override
  final String stopNameNe;
  @override
  final double lat;
  @override
  final double lng;
  @override
  @TimestampConverter()
  final DateTime timestamp;

  /// Create a copy of TapEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TapEventCopyWith<_TapEvent> get copyWith =>
      __$TapEventCopyWithImpl<_TapEvent>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TapEventToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TapEvent &&
            (identical(other.stopId, stopId) || other.stopId == stopId) &&
            (identical(other.stopName, stopName) ||
                other.stopName == stopName) &&
            (identical(other.stopNameNe, stopNameNe) ||
                other.stopNameNe == stopNameNe) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, stopId, stopName, stopNameNe, lat, lng, timestamp);

  @override
  String toString() {
    return 'TapEvent(stopId: $stopId, stopName: $stopName, stopNameNe: $stopNameNe, lat: $lat, lng: $lng, timestamp: $timestamp)';
  }
}

/// @nodoc
abstract mixin class _$TapEventCopyWith<$Res>
    implements $TapEventCopyWith<$Res> {
  factory _$TapEventCopyWith(_TapEvent value, $Res Function(_TapEvent) _then) =
      __$TapEventCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String stopId,
      String stopName,
      String stopNameNe,
      double lat,
      double lng,
      @TimestampConverter() DateTime timestamp});
}

/// @nodoc
class __$TapEventCopyWithImpl<$Res> implements _$TapEventCopyWith<$Res> {
  __$TapEventCopyWithImpl(this._self, this._then);

  final _TapEvent _self;
  final $Res Function(_TapEvent) _then;

  /// Create a copy of TapEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? stopId = null,
    Object? stopName = null,
    Object? stopNameNe = null,
    Object? lat = null,
    Object? lng = null,
    Object? timestamp = null,
  }) {
    return _then(_TapEvent(
      stopId: null == stopId
          ? _self.stopId
          : stopId // ignore: cast_nullable_to_non_nullable
              as String,
      stopName: null == stopName
          ? _self.stopName
          : stopName // ignore: cast_nullable_to_non_nullable
              as String,
      stopNameNe: null == stopNameNe
          ? _self.stopNameNe
          : stopNameNe // ignore: cast_nullable_to_non_nullable
              as String,
      lat: null == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double,
      lng: null == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

// dart format on
