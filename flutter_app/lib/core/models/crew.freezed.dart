// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'crew.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CrewMember {
  String get phone;
  String get name;
  CrewRole get role;
  String? get uid;
  String? get licenseNo;

  /// The bus this crew member is currently signed on to. Null when off shift.
  String? get busId;
  String? get shiftId;

  /// Create a copy of CrewMember
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CrewMemberCopyWith<CrewMember> get copyWith =>
      _$CrewMemberCopyWithImpl<CrewMember>(this as CrewMember, _$identity);

  /// Serializes this CrewMember to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CrewMember &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.licenseNo, licenseNo) ||
                other.licenseNo == licenseNo) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.shiftId, shiftId) || other.shiftId == shiftId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, phone, name, role, uid, licenseNo, busId, shiftId);

  @override
  String toString() {
    return 'CrewMember(phone: $phone, name: $name, role: $role, uid: $uid, licenseNo: $licenseNo, busId: $busId, shiftId: $shiftId)';
  }
}

/// @nodoc
abstract mixin class $CrewMemberCopyWith<$Res> {
  factory $CrewMemberCopyWith(
          CrewMember value, $Res Function(CrewMember) _then) =
      _$CrewMemberCopyWithImpl;
  @useResult
  $Res call(
      {String phone,
      String name,
      CrewRole role,
      String? uid,
      String? licenseNo,
      String? busId,
      String? shiftId});
}

/// @nodoc
class _$CrewMemberCopyWithImpl<$Res> implements $CrewMemberCopyWith<$Res> {
  _$CrewMemberCopyWithImpl(this._self, this._then);

  final CrewMember _self;
  final $Res Function(CrewMember) _then;

  /// Create a copy of CrewMember
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? phone = null,
    Object? name = null,
    Object? role = null,
    Object? uid = freezed,
    Object? licenseNo = freezed,
    Object? busId = freezed,
    Object? shiftId = freezed,
  }) {
    return _then(_self.copyWith(
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as CrewRole,
      uid: freezed == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String?,
      licenseNo: freezed == licenseNo
          ? _self.licenseNo
          : licenseNo // ignore: cast_nullable_to_non_nullable
              as String?,
      busId: freezed == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String?,
      shiftId: freezed == shiftId
          ? _self.shiftId
          : shiftId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// Adds pattern-matching-related methods to [CrewMember].
extension CrewMemberPatterns on CrewMember {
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
    TResult Function(_CrewMember value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CrewMember() when $default != null:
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
    TResult Function(_CrewMember value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CrewMember():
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
    TResult? Function(_CrewMember value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CrewMember() when $default != null:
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
    TResult Function(String phone, String name, CrewRole role, String? uid,
            String? licenseNo, String? busId, String? shiftId)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CrewMember() when $default != null:
        return $default(_that.phone, _that.name, _that.role, _that.uid,
            _that.licenseNo, _that.busId, _that.shiftId);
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
    TResult Function(String phone, String name, CrewRole role, String? uid,
            String? licenseNo, String? busId, String? shiftId)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CrewMember():
        return $default(_that.phone, _that.name, _that.role, _that.uid,
            _that.licenseNo, _that.busId, _that.shiftId);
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
    TResult? Function(String phone, String name, CrewRole role, String? uid,
            String? licenseNo, String? busId, String? shiftId)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CrewMember() when $default != null:
        return $default(_that.phone, _that.name, _that.role, _that.uid,
            _that.licenseNo, _that.busId, _that.shiftId);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _CrewMember implements CrewMember {
  const _CrewMember(
      {required this.phone,
      required this.name,
      required this.role,
      this.uid,
      this.licenseNo,
      this.busId,
      this.shiftId});
  factory _CrewMember.fromJson(Map<String, dynamic> json) =>
      _$CrewMemberFromJson(json);

  @override
  final String phone;
  @override
  final String name;
  @override
  final CrewRole role;
  @override
  final String? uid;
  @override
  final String? licenseNo;

  /// The bus this crew member is currently signed on to. Null when off shift.
  @override
  final String? busId;
  @override
  final String? shiftId;

  /// Create a copy of CrewMember
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CrewMemberCopyWith<_CrewMember> get copyWith =>
      __$CrewMemberCopyWithImpl<_CrewMember>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CrewMemberToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CrewMember &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.licenseNo, licenseNo) ||
                other.licenseNo == licenseNo) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.shiftId, shiftId) || other.shiftId == shiftId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, phone, name, role, uid, licenseNo, busId, shiftId);

  @override
  String toString() {
    return 'CrewMember(phone: $phone, name: $name, role: $role, uid: $uid, licenseNo: $licenseNo, busId: $busId, shiftId: $shiftId)';
  }
}

/// @nodoc
abstract mixin class _$CrewMemberCopyWith<$Res>
    implements $CrewMemberCopyWith<$Res> {
  factory _$CrewMemberCopyWith(
          _CrewMember value, $Res Function(_CrewMember) _then) =
      __$CrewMemberCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String phone,
      String name,
      CrewRole role,
      String? uid,
      String? licenseNo,
      String? busId,
      String? shiftId});
}

/// @nodoc
class __$CrewMemberCopyWithImpl<$Res> implements _$CrewMemberCopyWith<$Res> {
  __$CrewMemberCopyWithImpl(this._self, this._then);

  final _CrewMember _self;
  final $Res Function(_CrewMember) _then;

  /// Create a copy of CrewMember
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? phone = null,
    Object? name = null,
    Object? role = null,
    Object? uid = freezed,
    Object? licenseNo = freezed,
    Object? busId = freezed,
    Object? shiftId = freezed,
  }) {
    return _then(_CrewMember(
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as CrewRole,
      uid: freezed == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String?,
      licenseNo: freezed == licenseNo
          ? _self.licenseNo
          : licenseNo // ignore: cast_nullable_to_non_nullable
              as String?,
      busId: freezed == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String?,
      shiftId: freezed == shiftId
          ? _self.shiftId
          : shiftId // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$Shift {
  String get id;
  String get crewPhone;
  String get crewName;
  CrewRole get role;
  String get busId;
  @TimestampConverter()
  DateTime get startedAt;
  @NullableTimestampConverter()
  DateTime? get endedAt;
  int get tripsServed;
  double get revenue;

  /// Create a copy of Shift
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ShiftCopyWith<Shift> get copyWith =>
      _$ShiftCopyWithImpl<Shift>(this as Shift, _$identity);

  /// Serializes this Shift to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Shift &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.crewPhone, crewPhone) ||
                other.crewPhone == crewPhone) &&
            (identical(other.crewName, crewName) ||
                other.crewName == crewName) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.endedAt, endedAt) || other.endedAt == endedAt) &&
            (identical(other.tripsServed, tripsServed) ||
                other.tripsServed == tripsServed) &&
            (identical(other.revenue, revenue) || other.revenue == revenue));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, crewPhone, crewName, role,
      busId, startedAt, endedAt, tripsServed, revenue);

  @override
  String toString() {
    return 'Shift(id: $id, crewPhone: $crewPhone, crewName: $crewName, role: $role, busId: $busId, startedAt: $startedAt, endedAt: $endedAt, tripsServed: $tripsServed, revenue: $revenue)';
  }
}

/// @nodoc
abstract mixin class $ShiftCopyWith<$Res> {
  factory $ShiftCopyWith(Shift value, $Res Function(Shift) _then) =
      _$ShiftCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String crewPhone,
      String crewName,
      CrewRole role,
      String busId,
      @TimestampConverter() DateTime startedAt,
      @NullableTimestampConverter() DateTime? endedAt,
      int tripsServed,
      double revenue});
}

/// @nodoc
class _$ShiftCopyWithImpl<$Res> implements $ShiftCopyWith<$Res> {
  _$ShiftCopyWithImpl(this._self, this._then);

  final Shift _self;
  final $Res Function(Shift) _then;

  /// Create a copy of Shift
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? crewPhone = null,
    Object? crewName = null,
    Object? role = null,
    Object? busId = null,
    Object? startedAt = null,
    Object? endedAt = freezed,
    Object? tripsServed = null,
    Object? revenue = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      crewPhone: null == crewPhone
          ? _self.crewPhone
          : crewPhone // ignore: cast_nullable_to_non_nullable
              as String,
      crewName: null == crewName
          ? _self.crewName
          : crewName // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as CrewRole,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      startedAt: null == startedAt
          ? _self.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endedAt: freezed == endedAt
          ? _self.endedAt
          : endedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      tripsServed: null == tripsServed
          ? _self.tripsServed
          : tripsServed // ignore: cast_nullable_to_non_nullable
              as int,
      revenue: null == revenue
          ? _self.revenue
          : revenue // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// Adds pattern-matching-related methods to [Shift].
extension ShiftPatterns on Shift {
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
    TResult Function(_Shift value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Shift() when $default != null:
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
    TResult Function(_Shift value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Shift():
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
    TResult? Function(_Shift value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Shift() when $default != null:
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
            String crewPhone,
            String crewName,
            CrewRole role,
            String busId,
            @TimestampConverter() DateTime startedAt,
            @NullableTimestampConverter() DateTime? endedAt,
            int tripsServed,
            double revenue)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Shift() when $default != null:
        return $default(
            _that.id,
            _that.crewPhone,
            _that.crewName,
            _that.role,
            _that.busId,
            _that.startedAt,
            _that.endedAt,
            _that.tripsServed,
            _that.revenue);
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
            String crewPhone,
            String crewName,
            CrewRole role,
            String busId,
            @TimestampConverter() DateTime startedAt,
            @NullableTimestampConverter() DateTime? endedAt,
            int tripsServed,
            double revenue)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Shift():
        return $default(
            _that.id,
            _that.crewPhone,
            _that.crewName,
            _that.role,
            _that.busId,
            _that.startedAt,
            _that.endedAt,
            _that.tripsServed,
            _that.revenue);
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
            String crewPhone,
            String crewName,
            CrewRole role,
            String busId,
            @TimestampConverter() DateTime startedAt,
            @NullableTimestampConverter() DateTime? endedAt,
            int tripsServed,
            double revenue)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Shift() when $default != null:
        return $default(
            _that.id,
            _that.crewPhone,
            _that.crewName,
            _that.role,
            _that.busId,
            _that.startedAt,
            _that.endedAt,
            _that.tripsServed,
            _that.revenue);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Shift extends Shift {
  const _Shift(
      {required this.id,
      required this.crewPhone,
      required this.crewName,
      required this.role,
      required this.busId,
      @TimestampConverter() required this.startedAt,
      @NullableTimestampConverter() this.endedAt,
      this.tripsServed = 0,
      this.revenue = 0})
      : super._();
  factory _Shift.fromJson(Map<String, dynamic> json) => _$ShiftFromJson(json);

  @override
  final String id;
  @override
  final String crewPhone;
  @override
  final String crewName;
  @override
  final CrewRole role;
  @override
  final String busId;
  @override
  @TimestampConverter()
  final DateTime startedAt;
  @override
  @NullableTimestampConverter()
  final DateTime? endedAt;
  @override
  @JsonKey()
  final int tripsServed;
  @override
  @JsonKey()
  final double revenue;

  /// Create a copy of Shift
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ShiftCopyWith<_Shift> get copyWith =>
      __$ShiftCopyWithImpl<_Shift>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ShiftToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Shift &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.crewPhone, crewPhone) ||
                other.crewPhone == crewPhone) &&
            (identical(other.crewName, crewName) ||
                other.crewName == crewName) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.endedAt, endedAt) || other.endedAt == endedAt) &&
            (identical(other.tripsServed, tripsServed) ||
                other.tripsServed == tripsServed) &&
            (identical(other.revenue, revenue) || other.revenue == revenue));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, crewPhone, crewName, role,
      busId, startedAt, endedAt, tripsServed, revenue);

  @override
  String toString() {
    return 'Shift(id: $id, crewPhone: $crewPhone, crewName: $crewName, role: $role, busId: $busId, startedAt: $startedAt, endedAt: $endedAt, tripsServed: $tripsServed, revenue: $revenue)';
  }
}

/// @nodoc
abstract mixin class _$ShiftCopyWith<$Res> implements $ShiftCopyWith<$Res> {
  factory _$ShiftCopyWith(_Shift value, $Res Function(_Shift) _then) =
      __$ShiftCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String crewPhone,
      String crewName,
      CrewRole role,
      String busId,
      @TimestampConverter() DateTime startedAt,
      @NullableTimestampConverter() DateTime? endedAt,
      int tripsServed,
      double revenue});
}

/// @nodoc
class __$ShiftCopyWithImpl<$Res> implements _$ShiftCopyWith<$Res> {
  __$ShiftCopyWithImpl(this._self, this._then);

  final _Shift _self;
  final $Res Function(_Shift) _then;

  /// Create a copy of Shift
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? crewPhone = null,
    Object? crewName = null,
    Object? role = null,
    Object? busId = null,
    Object? startedAt = null,
    Object? endedAt = freezed,
    Object? tripsServed = null,
    Object? revenue = null,
  }) {
    return _then(_Shift(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      crewPhone: null == crewPhone
          ? _self.crewPhone
          : crewPhone // ignore: cast_nullable_to_non_nullable
              as String,
      crewName: null == crewName
          ? _self.crewName
          : crewName // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as CrewRole,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      startedAt: null == startedAt
          ? _self.startedAt
          : startedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      endedAt: freezed == endedAt
          ? _self.endedAt
          : endedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      tripsServed: null == tripsServed
          ? _self.tripsServed
          : tripsServed // ignore: cast_nullable_to_non_nullable
              as int,
      revenue: null == revenue
          ? _self.revenue
          : revenue // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc
mixin _$Incident {
  String get id;
  String get crewPhone;
  String get crewName;
  CrewRole get role;
  String get busId;
  IncidentKind get kind;
  String get note;
  double? get lat;
  double? get lng;
  @TimestampConverter()
  DateTime get timestamp;
  String get status;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IncidentCopyWith<Incident> get copyWith =>
      _$IncidentCopyWithImpl<Incident>(this as Incident, _$identity);

  /// Serializes this Incident to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Incident &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.crewPhone, crewPhone) ||
                other.crewPhone == crewPhone) &&
            (identical(other.crewName, crewName) ||
                other.crewName == crewName) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, crewPhone, crewName, role,
      busId, kind, note, lat, lng, timestamp, status);

  @override
  String toString() {
    return 'Incident(id: $id, crewPhone: $crewPhone, crewName: $crewName, role: $role, busId: $busId, kind: $kind, note: $note, lat: $lat, lng: $lng, timestamp: $timestamp, status: $status)';
  }
}

/// @nodoc
abstract mixin class $IncidentCopyWith<$Res> {
  factory $IncidentCopyWith(Incident value, $Res Function(Incident) _then) =
      _$IncidentCopyWithImpl;
  @useResult
  $Res call(
      {String id,
      String crewPhone,
      String crewName,
      CrewRole role,
      String busId,
      IncidentKind kind,
      String note,
      double? lat,
      double? lng,
      @TimestampConverter() DateTime timestamp,
      String status});
}

/// @nodoc
class _$IncidentCopyWithImpl<$Res> implements $IncidentCopyWith<$Res> {
  _$IncidentCopyWithImpl(this._self, this._then);

  final Incident _self;
  final $Res Function(Incident) _then;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? crewPhone = null,
    Object? crewName = null,
    Object? role = null,
    Object? busId = null,
    Object? kind = null,
    Object? note = null,
    Object? lat = freezed,
    Object? lng = freezed,
    Object? timestamp = null,
    Object? status = null,
  }) {
    return _then(_self.copyWith(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      crewPhone: null == crewPhone
          ? _self.crewPhone
          : crewPhone // ignore: cast_nullable_to_non_nullable
              as String,
      crewName: null == crewName
          ? _self.crewName
          : crewName // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as CrewRole,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      kind: null == kind
          ? _self.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as IncidentKind,
      note: null == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String,
      lat: freezed == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double?,
      lng: freezed == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double?,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [Incident].
extension IncidentPatterns on Incident {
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
    TResult Function(_Incident value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Incident() when $default != null:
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
    TResult Function(_Incident value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Incident():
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
    TResult? Function(_Incident value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Incident() when $default != null:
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
            String crewPhone,
            String crewName,
            CrewRole role,
            String busId,
            IncidentKind kind,
            String note,
            double? lat,
            double? lng,
            @TimestampConverter() DateTime timestamp,
            String status)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Incident() when $default != null:
        return $default(
            _that.id,
            _that.crewPhone,
            _that.crewName,
            _that.role,
            _that.busId,
            _that.kind,
            _that.note,
            _that.lat,
            _that.lng,
            _that.timestamp,
            _that.status);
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
            String crewPhone,
            String crewName,
            CrewRole role,
            String busId,
            IncidentKind kind,
            String note,
            double? lat,
            double? lng,
            @TimestampConverter() DateTime timestamp,
            String status)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Incident():
        return $default(
            _that.id,
            _that.crewPhone,
            _that.crewName,
            _that.role,
            _that.busId,
            _that.kind,
            _that.note,
            _that.lat,
            _that.lng,
            _that.timestamp,
            _that.status);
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
            String crewPhone,
            String crewName,
            CrewRole role,
            String busId,
            IncidentKind kind,
            String note,
            double? lat,
            double? lng,
            @TimestampConverter() DateTime timestamp,
            String status)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Incident() when $default != null:
        return $default(
            _that.id,
            _that.crewPhone,
            _that.crewName,
            _that.role,
            _that.busId,
            _that.kind,
            _that.note,
            _that.lat,
            _that.lng,
            _that.timestamp,
            _that.status);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Incident implements Incident {
  const _Incident(
      {required this.id,
      required this.crewPhone,
      required this.crewName,
      required this.role,
      required this.busId,
      required this.kind,
      this.note = '',
      this.lat,
      this.lng,
      @TimestampConverter() required this.timestamp,
      this.status = 'open'});
  factory _Incident.fromJson(Map<String, dynamic> json) =>
      _$IncidentFromJson(json);

  @override
  final String id;
  @override
  final String crewPhone;
  @override
  final String crewName;
  @override
  final CrewRole role;
  @override
  final String busId;
  @override
  final IncidentKind kind;
  @override
  @JsonKey()
  final String note;
  @override
  final double? lat;
  @override
  final double? lng;
  @override
  @TimestampConverter()
  final DateTime timestamp;
  @override
  @JsonKey()
  final String status;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IncidentCopyWith<_Incident> get copyWith =>
      __$IncidentCopyWithImpl<_Incident>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$IncidentToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Incident &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.crewPhone, crewPhone) ||
                other.crewPhone == crewPhone) &&
            (identical(other.crewName, crewName) ||
                other.crewName == crewName) &&
            (identical(other.role, role) || other.role == role) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.lat, lat) || other.lat == lat) &&
            (identical(other.lng, lng) || other.lng == lng) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.status, status) || other.status == status));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, id, crewPhone, crewName, role,
      busId, kind, note, lat, lng, timestamp, status);

  @override
  String toString() {
    return 'Incident(id: $id, crewPhone: $crewPhone, crewName: $crewName, role: $role, busId: $busId, kind: $kind, note: $note, lat: $lat, lng: $lng, timestamp: $timestamp, status: $status)';
  }
}

/// @nodoc
abstract mixin class _$IncidentCopyWith<$Res>
    implements $IncidentCopyWith<$Res> {
  factory _$IncidentCopyWith(_Incident value, $Res Function(_Incident) _then) =
      __$IncidentCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String id,
      String crewPhone,
      String crewName,
      CrewRole role,
      String busId,
      IncidentKind kind,
      String note,
      double? lat,
      double? lng,
      @TimestampConverter() DateTime timestamp,
      String status});
}

/// @nodoc
class __$IncidentCopyWithImpl<$Res> implements _$IncidentCopyWith<$Res> {
  __$IncidentCopyWithImpl(this._self, this._then);

  final _Incident _self;
  final $Res Function(_Incident) _then;

  /// Create a copy of Incident
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? crewPhone = null,
    Object? crewName = null,
    Object? role = null,
    Object? busId = null,
    Object? kind = null,
    Object? note = null,
    Object? lat = freezed,
    Object? lng = freezed,
    Object? timestamp = null,
    Object? status = null,
  }) {
    return _then(_Incident(
      id: null == id
          ? _self.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      crewPhone: null == crewPhone
          ? _self.crewPhone
          : crewPhone // ignore: cast_nullable_to_non_nullable
              as String,
      crewName: null == crewName
          ? _self.crewName
          : crewName // ignore: cast_nullable_to_non_nullable
              as String,
      role: null == role
          ? _self.role
          : role // ignore: cast_nullable_to_non_nullable
              as CrewRole,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      kind: null == kind
          ? _self.kind
          : kind // ignore: cast_nullable_to_non_nullable
              as IncidentKind,
      note: null == note
          ? _self.note
          : note // ignore: cast_nullable_to_non_nullable
              as String,
      lat: freezed == lat
          ? _self.lat
          : lat // ignore: cast_nullable_to_non_nullable
              as double?,
      lng: freezed == lng
          ? _self.lng
          : lng // ignore: cast_nullable_to_non_nullable
              as double?,
      timestamp: null == timestamp
          ? _self.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
