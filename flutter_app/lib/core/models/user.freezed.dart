// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppUser {
  String get uid;
  String get name;
  String get phone;
  UserType get type;
  double get balance;
  List<String> get cardUids;
  UserSettings get settings;
  @TimestampConverter()
  DateTime get createdAt;

  /// Emergency travel credit already spent and not yet repaid.
  double get outstandingCredit;

  /// When the outstanding credit falls due. The card is suspended past this.
  @NullableTimestampConverter()
  DateTime? get creditDueAt;

  /// Set when credit went unpaid past its due date: no further travel until
  /// the debt is cleared.
  bool get suspended;

  /// Identity-verification state. Gates emergency credit and the higher
  /// balance limit; stored as a string so the enum can grow without a
  /// migration.
  String get kycStatus;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppUserCopyWith<AppUser> get copyWith =>
      _$AppUserCopyWithImpl<AppUser>(this as AppUser, _$identity);

  /// Serializes this AppUser to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppUser &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            const DeepCollectionEquality().equals(other.cardUids, cardUids) &&
            (identical(other.settings, settings) ||
                other.settings == settings) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.outstandingCredit, outstandingCredit) ||
                other.outstandingCredit == outstandingCredit) &&
            (identical(other.creditDueAt, creditDueAt) ||
                other.creditDueAt == creditDueAt) &&
            (identical(other.suspended, suspended) ||
                other.suspended == suspended) &&
            (identical(other.kycStatus, kycStatus) ||
                other.kycStatus == kycStatus));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      uid,
      name,
      phone,
      type,
      balance,
      const DeepCollectionEquality().hash(cardUids),
      settings,
      createdAt,
      outstandingCredit,
      creditDueAt,
      suspended,
      kycStatus);

  @override
  String toString() {
    return 'AppUser(uid: $uid, name: $name, phone: $phone, type: $type, balance: $balance, cardUids: $cardUids, settings: $settings, createdAt: $createdAt, outstandingCredit: $outstandingCredit, creditDueAt: $creditDueAt, suspended: $suspended, kycStatus: $kycStatus)';
  }
}

/// @nodoc
abstract mixin class $AppUserCopyWith<$Res> {
  factory $AppUserCopyWith(AppUser value, $Res Function(AppUser) _then) =
      _$AppUserCopyWithImpl;
  @useResult
  $Res call(
      {String uid,
      String name,
      String phone,
      UserType type,
      double balance,
      List<String> cardUids,
      UserSettings settings,
      @TimestampConverter() DateTime createdAt,
      double outstandingCredit,
      @NullableTimestampConverter() DateTime? creditDueAt,
      bool suspended,
      String kycStatus});

  $UserSettingsCopyWith<$Res> get settings;
}

/// @nodoc
class _$AppUserCopyWithImpl<$Res> implements $AppUserCopyWith<$Res> {
  _$AppUserCopyWithImpl(this._self, this._then);

  final AppUser _self;
  final $Res Function(AppUser) _then;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? name = null,
    Object? phone = null,
    Object? type = null,
    Object? balance = null,
    Object? cardUids = null,
    Object? settings = null,
    Object? createdAt = null,
    Object? outstandingCredit = null,
    Object? creditDueAt = freezed,
    Object? suspended = null,
    Object? kycStatus = null,
  }) {
    return _then(_self.copyWith(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as UserType,
      balance: null == balance
          ? _self.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      cardUids: null == cardUids
          ? _self.cardUids
          : cardUids // ignore: cast_nullable_to_non_nullable
              as List<String>,
      settings: null == settings
          ? _self.settings
          : settings // ignore: cast_nullable_to_non_nullable
              as UserSettings,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      outstandingCredit: null == outstandingCredit
          ? _self.outstandingCredit
          : outstandingCredit // ignore: cast_nullable_to_non_nullable
              as double,
      creditDueAt: freezed == creditDueAt
          ? _self.creditDueAt
          : creditDueAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      suspended: null == suspended
          ? _self.suspended
          : suspended // ignore: cast_nullable_to_non_nullable
              as bool,
      kycStatus: null == kycStatus
          ? _self.kycStatus
          : kycStatus // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserSettingsCopyWith<$Res> get settings {
    return $UserSettingsCopyWith<$Res>(_self.settings, (value) {
      return _then(_self.copyWith(settings: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AppUser].
extension AppUserPatterns on AppUser {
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
    TResult Function(_AppUser value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AppUser() when $default != null:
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
    TResult Function(_AppUser value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppUser():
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
    TResult? Function(_AppUser value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppUser() when $default != null:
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
            String uid,
            String name,
            String phone,
            UserType type,
            double balance,
            List<String> cardUids,
            UserSettings settings,
            @TimestampConverter() DateTime createdAt,
            double outstandingCredit,
            @NullableTimestampConverter() DateTime? creditDueAt,
            bool suspended,
            String kycStatus)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AppUser() when $default != null:
        return $default(
            _that.uid,
            _that.name,
            _that.phone,
            _that.type,
            _that.balance,
            _that.cardUids,
            _that.settings,
            _that.createdAt,
            _that.outstandingCredit,
            _that.creditDueAt,
            _that.suspended,
            _that.kycStatus);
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
            String uid,
            String name,
            String phone,
            UserType type,
            double balance,
            List<String> cardUids,
            UserSettings settings,
            @TimestampConverter() DateTime createdAt,
            double outstandingCredit,
            @NullableTimestampConverter() DateTime? creditDueAt,
            bool suspended,
            String kycStatus)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppUser():
        return $default(
            _that.uid,
            _that.name,
            _that.phone,
            _that.type,
            _that.balance,
            _that.cardUids,
            _that.settings,
            _that.createdAt,
            _that.outstandingCredit,
            _that.creditDueAt,
            _that.suspended,
            _that.kycStatus);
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
            String uid,
            String name,
            String phone,
            UserType type,
            double balance,
            List<String> cardUids,
            UserSettings settings,
            @TimestampConverter() DateTime createdAt,
            double outstandingCredit,
            @NullableTimestampConverter() DateTime? creditDueAt,
            bool suspended,
            String kycStatus)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AppUser() when $default != null:
        return $default(
            _that.uid,
            _that.name,
            _that.phone,
            _that.type,
            _that.balance,
            _that.cardUids,
            _that.settings,
            _that.createdAt,
            _that.outstandingCredit,
            _that.creditDueAt,
            _that.suspended,
            _that.kycStatus);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AppUser implements AppUser {
  const _AppUser(
      {required this.uid,
      required this.name,
      required this.phone,
      required this.type,
      required this.balance,
      final List<String> cardUids = const <String>[],
      required this.settings,
      @TimestampConverter() required this.createdAt,
      this.outstandingCredit = 0,
      @NullableTimestampConverter() this.creditDueAt,
      this.suspended = false,
      this.kycStatus = 'unverified'})
      : _cardUids = cardUids;
  factory _AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);

  @override
  final String uid;
  @override
  final String name;
  @override
  final String phone;
  @override
  final UserType type;
  @override
  final double balance;
  final List<String> _cardUids;
  @override
  @JsonKey()
  List<String> get cardUids {
    if (_cardUids is EqualUnmodifiableListView) return _cardUids;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_cardUids);
  }

  @override
  final UserSettings settings;
  @override
  @TimestampConverter()
  final DateTime createdAt;

  /// Emergency travel credit already spent and not yet repaid.
  @override
  @JsonKey()
  final double outstandingCredit;

  /// When the outstanding credit falls due. The card is suspended past this.
  @override
  @NullableTimestampConverter()
  final DateTime? creditDueAt;

  /// Set when credit went unpaid past its due date: no further travel until
  /// the debt is cleared.
  @override
  @JsonKey()
  final bool suspended;

  /// Identity-verification state. Gates emergency credit and the higher
  /// balance limit; stored as a string so the enum can grow without a
  /// migration.
  @override
  @JsonKey()
  final String kycStatus;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AppUserCopyWith<_AppUser> get copyWith =>
      __$AppUserCopyWithImpl<_AppUser>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AppUserToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AppUser &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.balance, balance) || other.balance == balance) &&
            const DeepCollectionEquality().equals(other._cardUids, _cardUids) &&
            (identical(other.settings, settings) ||
                other.settings == settings) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.outstandingCredit, outstandingCredit) ||
                other.outstandingCredit == outstandingCredit) &&
            (identical(other.creditDueAt, creditDueAt) ||
                other.creditDueAt == creditDueAt) &&
            (identical(other.suspended, suspended) ||
                other.suspended == suspended) &&
            (identical(other.kycStatus, kycStatus) ||
                other.kycStatus == kycStatus));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      uid,
      name,
      phone,
      type,
      balance,
      const DeepCollectionEquality().hash(_cardUids),
      settings,
      createdAt,
      outstandingCredit,
      creditDueAt,
      suspended,
      kycStatus);

  @override
  String toString() {
    return 'AppUser(uid: $uid, name: $name, phone: $phone, type: $type, balance: $balance, cardUids: $cardUids, settings: $settings, createdAt: $createdAt, outstandingCredit: $outstandingCredit, creditDueAt: $creditDueAt, suspended: $suspended, kycStatus: $kycStatus)';
  }
}

/// @nodoc
abstract mixin class _$AppUserCopyWith<$Res> implements $AppUserCopyWith<$Res> {
  factory _$AppUserCopyWith(_AppUser value, $Res Function(_AppUser) _then) =
      __$AppUserCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String uid,
      String name,
      String phone,
      UserType type,
      double balance,
      List<String> cardUids,
      UserSettings settings,
      @TimestampConverter() DateTime createdAt,
      double outstandingCredit,
      @NullableTimestampConverter() DateTime? creditDueAt,
      bool suspended,
      String kycStatus});

  @override
  $UserSettingsCopyWith<$Res> get settings;
}

/// @nodoc
class __$AppUserCopyWithImpl<$Res> implements _$AppUserCopyWith<$Res> {
  __$AppUserCopyWithImpl(this._self, this._then);

  final _AppUser _self;
  final $Res Function(_AppUser) _then;

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? uid = null,
    Object? name = null,
    Object? phone = null,
    Object? type = null,
    Object? balance = null,
    Object? cardUids = null,
    Object? settings = null,
    Object? createdAt = null,
    Object? outstandingCredit = null,
    Object? creditDueAt = freezed,
    Object? suspended = null,
    Object? kycStatus = null,
  }) {
    return _then(_AppUser(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      name: null == name
          ? _self.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      phone: null == phone
          ? _self.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String,
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as UserType,
      balance: null == balance
          ? _self.balance
          : balance // ignore: cast_nullable_to_non_nullable
              as double,
      cardUids: null == cardUids
          ? _self._cardUids
          : cardUids // ignore: cast_nullable_to_non_nullable
              as List<String>,
      settings: null == settings
          ? _self.settings
          : settings // ignore: cast_nullable_to_non_nullable
              as UserSettings,
      createdAt: null == createdAt
          ? _self.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      outstandingCredit: null == outstandingCredit
          ? _self.outstandingCredit
          : outstandingCredit // ignore: cast_nullable_to_non_nullable
              as double,
      creditDueAt: freezed == creditDueAt
          ? _self.creditDueAt
          : creditDueAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      suspended: null == suspended
          ? _self.suspended
          : suspended // ignore: cast_nullable_to_non_nullable
              as bool,
      kycStatus: null == kycStatus
          ? _self.kycStatus
          : kycStatus // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  /// Create a copy of AppUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserSettingsCopyWith<$Res> get settings {
    return $UserSettingsCopyWith<$Res>(_self.settings, (value) {
      return _then(_self.copyWith(settings: value));
    });
  }
}

/// @nodoc
mixin _$UserSettings {
  String get language;
  bool get darkMode;
  bool get notificationsEnabled;
  bool get sosEnabled;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserSettingsCopyWith<UserSettings> get copyWith =>
      _$UserSettingsCopyWithImpl<UserSettings>(
          this as UserSettings, _$identity);

  /// Serializes this UserSettings to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserSettings &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.darkMode, darkMode) ||
                other.darkMode == darkMode) &&
            (identical(other.notificationsEnabled, notificationsEnabled) ||
                other.notificationsEnabled == notificationsEnabled) &&
            (identical(other.sosEnabled, sosEnabled) ||
                other.sosEnabled == sosEnabled));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, language, darkMode, notificationsEnabled, sosEnabled);

  @override
  String toString() {
    return 'UserSettings(language: $language, darkMode: $darkMode, notificationsEnabled: $notificationsEnabled, sosEnabled: $sosEnabled)';
  }
}

/// @nodoc
abstract mixin class $UserSettingsCopyWith<$Res> {
  factory $UserSettingsCopyWith(
          UserSettings value, $Res Function(UserSettings) _then) =
      _$UserSettingsCopyWithImpl;
  @useResult
  $Res call(
      {String language,
      bool darkMode,
      bool notificationsEnabled,
      bool sosEnabled});
}

/// @nodoc
class _$UserSettingsCopyWithImpl<$Res> implements $UserSettingsCopyWith<$Res> {
  _$UserSettingsCopyWithImpl(this._self, this._then);

  final UserSettings _self;
  final $Res Function(UserSettings) _then;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? darkMode = null,
    Object? notificationsEnabled = null,
    Object? sosEnabled = null,
  }) {
    return _then(_self.copyWith(
      language: null == language
          ? _self.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      darkMode: null == darkMode
          ? _self.darkMode
          : darkMode // ignore: cast_nullable_to_non_nullable
              as bool,
      notificationsEnabled: null == notificationsEnabled
          ? _self.notificationsEnabled
          : notificationsEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      sosEnabled: null == sosEnabled
          ? _self.sosEnabled
          : sosEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [UserSettings].
extension UserSettingsPatterns on UserSettings {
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
    TResult Function(_UserSettings value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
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
    TResult Function(_UserSettings value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings():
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
    TResult? Function(_UserSettings value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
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
    TResult Function(String language, bool darkMode, bool notificationsEnabled,
            bool sosEnabled)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
        return $default(_that.language, _that.darkMode,
            _that.notificationsEnabled, _that.sosEnabled);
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
    TResult Function(String language, bool darkMode, bool notificationsEnabled,
            bool sosEnabled)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings():
        return $default(_that.language, _that.darkMode,
            _that.notificationsEnabled, _that.sosEnabled);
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
    TResult? Function(String language, bool darkMode, bool notificationsEnabled,
            bool sosEnabled)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
        return $default(_that.language, _that.darkMode,
            _that.notificationsEnabled, _that.sosEnabled);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserSettings implements UserSettings {
  const _UserSettings(
      {this.language = 'ne',
      this.darkMode = false,
      this.notificationsEnabled = true,
      this.sosEnabled = true});
  factory _UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  @override
  @JsonKey()
  final String language;
  @override
  @JsonKey()
  final bool darkMode;
  @override
  @JsonKey()
  final bool notificationsEnabled;
  @override
  @JsonKey()
  final bool sosEnabled;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserSettingsCopyWith<_UserSettings> get copyWith =>
      __$UserSettingsCopyWithImpl<_UserSettings>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserSettingsToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserSettings &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.darkMode, darkMode) ||
                other.darkMode == darkMode) &&
            (identical(other.notificationsEnabled, notificationsEnabled) ||
                other.notificationsEnabled == notificationsEnabled) &&
            (identical(other.sosEnabled, sosEnabled) ||
                other.sosEnabled == sosEnabled));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
      runtimeType, language, darkMode, notificationsEnabled, sosEnabled);

  @override
  String toString() {
    return 'UserSettings(language: $language, darkMode: $darkMode, notificationsEnabled: $notificationsEnabled, sosEnabled: $sosEnabled)';
  }
}

/// @nodoc
abstract mixin class _$UserSettingsCopyWith<$Res>
    implements $UserSettingsCopyWith<$Res> {
  factory _$UserSettingsCopyWith(
          _UserSettings value, $Res Function(_UserSettings) _then) =
      __$UserSettingsCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String language,
      bool darkMode,
      bool notificationsEnabled,
      bool sosEnabled});
}

/// @nodoc
class __$UserSettingsCopyWithImpl<$Res>
    implements _$UserSettingsCopyWith<$Res> {
  __$UserSettingsCopyWithImpl(this._self, this._then);

  final _UserSettings _self;
  final $Res Function(_UserSettings) _then;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? language = null,
    Object? darkMode = null,
    Object? notificationsEnabled = null,
    Object? sosEnabled = null,
  }) {
    return _then(_UserSettings(
      language: null == language
          ? _self.language
          : language // ignore: cast_nullable_to_non_nullable
              as String,
      darkMode: null == darkMode
          ? _self.darkMode
          : darkMode // ignore: cast_nullable_to_non_nullable
              as bool,
      notificationsEnabled: null == notificationsEnabled
          ? _self.notificationsEnabled
          : notificationsEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
      sosEnabled: null == sosEnabled
          ? _self.sosEnabled
          : sosEnabled // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
