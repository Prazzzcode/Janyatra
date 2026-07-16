// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'kyc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$KycRecord {
  String get uid;
  String get fullName;
  @NullableTimestampConverter()
  DateTime? get dob;
  String? get gender;
  String?
      get occupation; // Address. Captured and stored, but — like the ID — not verified against a
// registry in this build; that is a labelled production step.
  String? get province;
  String? get district;
  String? get municipality;
  int? get ward;
  String? get tole;
  IdDocumentType get documentType;
  String get documentNumber;
  String? get institution;
  KycStatus get status;
  List<String> get reasons;
  double get confidence;
  bool get photoAttached;
  @TimestampConverter()
  DateTime get submittedAt;
  @NullableTimestampConverter()
  DateTime? get decidedAt;

  /// Create a copy of KycRecord
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $KycRecordCopyWith<KycRecord> get copyWith =>
      _$KycRecordCopyWithImpl<KycRecord>(this as KycRecord, _$identity);

  /// Serializes this KycRecord to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is KycRecord &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.dob, dob) || other.dob == dob) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.occupation, occupation) ||
                other.occupation == occupation) &&
            (identical(other.province, province) ||
                other.province == province) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.municipality, municipality) ||
                other.municipality == municipality) &&
            (identical(other.ward, ward) || other.ward == ward) &&
            (identical(other.tole, tole) || other.tole == tole) &&
            (identical(other.documentType, documentType) ||
                other.documentType == documentType) &&
            (identical(other.documentNumber, documentNumber) ||
                other.documentNumber == documentNumber) &&
            (identical(other.institution, institution) ||
                other.institution == institution) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other.reasons, reasons) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.photoAttached, photoAttached) ||
                other.photoAttached == photoAttached) &&
            (identical(other.submittedAt, submittedAt) ||
                other.submittedAt == submittedAt) &&
            (identical(other.decidedAt, decidedAt) ||
                other.decidedAt == decidedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        uid,
        fullName,
        dob,
        gender,
        occupation,
        province,
        district,
        municipality,
        ward,
        tole,
        documentType,
        documentNumber,
        institution,
        status,
        const DeepCollectionEquality().hash(reasons),
        confidence,
        photoAttached,
        submittedAt,
        decidedAt
      ]);

  @override
  String toString() {
    return 'KycRecord(uid: $uid, fullName: $fullName, dob: $dob, gender: $gender, occupation: $occupation, province: $province, district: $district, municipality: $municipality, ward: $ward, tole: $tole, documentType: $documentType, documentNumber: $documentNumber, institution: $institution, status: $status, reasons: $reasons, confidence: $confidence, photoAttached: $photoAttached, submittedAt: $submittedAt, decidedAt: $decidedAt)';
  }
}

/// @nodoc
abstract mixin class $KycRecordCopyWith<$Res> {
  factory $KycRecordCopyWith(KycRecord value, $Res Function(KycRecord) _then) =
      _$KycRecordCopyWithImpl;
  @useResult
  $Res call(
      {String uid,
      String fullName,
      @NullableTimestampConverter() DateTime? dob,
      String? gender,
      String? occupation,
      String? province,
      String? district,
      String? municipality,
      int? ward,
      String? tole,
      IdDocumentType documentType,
      String documentNumber,
      String? institution,
      KycStatus status,
      List<String> reasons,
      double confidence,
      bool photoAttached,
      @TimestampConverter() DateTime submittedAt,
      @NullableTimestampConverter() DateTime? decidedAt});
}

/// @nodoc
class _$KycRecordCopyWithImpl<$Res> implements $KycRecordCopyWith<$Res> {
  _$KycRecordCopyWithImpl(this._self, this._then);

  final KycRecord _self;
  final $Res Function(KycRecord) _then;

  /// Create a copy of KycRecord
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uid = null,
    Object? fullName = null,
    Object? dob = freezed,
    Object? gender = freezed,
    Object? occupation = freezed,
    Object? province = freezed,
    Object? district = freezed,
    Object? municipality = freezed,
    Object? ward = freezed,
    Object? tole = freezed,
    Object? documentType = null,
    Object? documentNumber = null,
    Object? institution = freezed,
    Object? status = null,
    Object? reasons = null,
    Object? confidence = null,
    Object? photoAttached = null,
    Object? submittedAt = null,
    Object? decidedAt = freezed,
  }) {
    return _then(_self.copyWith(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      fullName: null == fullName
          ? _self.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      dob: freezed == dob
          ? _self.dob
          : dob // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      gender: freezed == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String?,
      occupation: freezed == occupation
          ? _self.occupation
          : occupation // ignore: cast_nullable_to_non_nullable
              as String?,
      province: freezed == province
          ? _self.province
          : province // ignore: cast_nullable_to_non_nullable
              as String?,
      district: freezed == district
          ? _self.district
          : district // ignore: cast_nullable_to_non_nullable
              as String?,
      municipality: freezed == municipality
          ? _self.municipality
          : municipality // ignore: cast_nullable_to_non_nullable
              as String?,
      ward: freezed == ward
          ? _self.ward
          : ward // ignore: cast_nullable_to_non_nullable
              as int?,
      tole: freezed == tole
          ? _self.tole
          : tole // ignore: cast_nullable_to_non_nullable
              as String?,
      documentType: null == documentType
          ? _self.documentType
          : documentType // ignore: cast_nullable_to_non_nullable
              as IdDocumentType,
      documentNumber: null == documentNumber
          ? _self.documentNumber
          : documentNumber // ignore: cast_nullable_to_non_nullable
              as String,
      institution: freezed == institution
          ? _self.institution
          : institution // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as KycStatus,
      reasons: null == reasons
          ? _self.reasons
          : reasons // ignore: cast_nullable_to_non_nullable
              as List<String>,
      confidence: null == confidence
          ? _self.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as double,
      photoAttached: null == photoAttached
          ? _self.photoAttached
          : photoAttached // ignore: cast_nullable_to_non_nullable
              as bool,
      submittedAt: null == submittedAt
          ? _self.submittedAt
          : submittedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      decidedAt: freezed == decidedAt
          ? _self.decidedAt
          : decidedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// Adds pattern-matching-related methods to [KycRecord].
extension KycRecordPatterns on KycRecord {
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
    TResult Function(_KycRecord value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _KycRecord() when $default != null:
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
    TResult Function(_KycRecord value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KycRecord():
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
    TResult? Function(_KycRecord value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KycRecord() when $default != null:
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
            String fullName,
            @NullableTimestampConverter() DateTime? dob,
            String? gender,
            String? occupation,
            String? province,
            String? district,
            String? municipality,
            int? ward,
            String? tole,
            IdDocumentType documentType,
            String documentNumber,
            String? institution,
            KycStatus status,
            List<String> reasons,
            double confidence,
            bool photoAttached,
            @TimestampConverter() DateTime submittedAt,
            @NullableTimestampConverter() DateTime? decidedAt)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _KycRecord() when $default != null:
        return $default(
            _that.uid,
            _that.fullName,
            _that.dob,
            _that.gender,
            _that.occupation,
            _that.province,
            _that.district,
            _that.municipality,
            _that.ward,
            _that.tole,
            _that.documentType,
            _that.documentNumber,
            _that.institution,
            _that.status,
            _that.reasons,
            _that.confidence,
            _that.photoAttached,
            _that.submittedAt,
            _that.decidedAt);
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
            String fullName,
            @NullableTimestampConverter() DateTime? dob,
            String? gender,
            String? occupation,
            String? province,
            String? district,
            String? municipality,
            int? ward,
            String? tole,
            IdDocumentType documentType,
            String documentNumber,
            String? institution,
            KycStatus status,
            List<String> reasons,
            double confidence,
            bool photoAttached,
            @TimestampConverter() DateTime submittedAt,
            @NullableTimestampConverter() DateTime? decidedAt)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KycRecord():
        return $default(
            _that.uid,
            _that.fullName,
            _that.dob,
            _that.gender,
            _that.occupation,
            _that.province,
            _that.district,
            _that.municipality,
            _that.ward,
            _that.tole,
            _that.documentType,
            _that.documentNumber,
            _that.institution,
            _that.status,
            _that.reasons,
            _that.confidence,
            _that.photoAttached,
            _that.submittedAt,
            _that.decidedAt);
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
            String fullName,
            @NullableTimestampConverter() DateTime? dob,
            String? gender,
            String? occupation,
            String? province,
            String? district,
            String? municipality,
            int? ward,
            String? tole,
            IdDocumentType documentType,
            String documentNumber,
            String? institution,
            KycStatus status,
            List<String> reasons,
            double confidence,
            bool photoAttached,
            @TimestampConverter() DateTime submittedAt,
            @NullableTimestampConverter() DateTime? decidedAt)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _KycRecord() when $default != null:
        return $default(
            _that.uid,
            _that.fullName,
            _that.dob,
            _that.gender,
            _that.occupation,
            _that.province,
            _that.district,
            _that.municipality,
            _that.ward,
            _that.tole,
            _that.documentType,
            _that.documentNumber,
            _that.institution,
            _that.status,
            _that.reasons,
            _that.confidence,
            _that.photoAttached,
            _that.submittedAt,
            _that.decidedAt);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _KycRecord implements KycRecord {
  const _KycRecord(
      {required this.uid,
      required this.fullName,
      @NullableTimestampConverter() this.dob,
      this.gender,
      this.occupation,
      this.province,
      this.district,
      this.municipality,
      this.ward,
      this.tole,
      required this.documentType,
      required this.documentNumber,
      this.institution,
      required this.status,
      final List<String> reasons = const <String>[],
      this.confidence = 0,
      this.photoAttached = false,
      @TimestampConverter() required this.submittedAt,
      @NullableTimestampConverter() this.decidedAt})
      : _reasons = reasons;
  factory _KycRecord.fromJson(Map<String, dynamic> json) =>
      _$KycRecordFromJson(json);

  @override
  final String uid;
  @override
  final String fullName;
  @override
  @NullableTimestampConverter()
  final DateTime? dob;
  @override
  final String? gender;
  @override
  final String? occupation;
// Address. Captured and stored, but — like the ID — not verified against a
// registry in this build; that is a labelled production step.
  @override
  final String? province;
  @override
  final String? district;
  @override
  final String? municipality;
  @override
  final int? ward;
  @override
  final String? tole;
  @override
  final IdDocumentType documentType;
  @override
  final String documentNumber;
  @override
  final String? institution;
  @override
  final KycStatus status;
  final List<String> _reasons;
  @override
  @JsonKey()
  List<String> get reasons {
    if (_reasons is EqualUnmodifiableListView) return _reasons;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_reasons);
  }

  @override
  @JsonKey()
  final double confidence;
  @override
  @JsonKey()
  final bool photoAttached;
  @override
  @TimestampConverter()
  final DateTime submittedAt;
  @override
  @NullableTimestampConverter()
  final DateTime? decidedAt;

  /// Create a copy of KycRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$KycRecordCopyWith<_KycRecord> get copyWith =>
      __$KycRecordCopyWithImpl<_KycRecord>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$KycRecordToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _KycRecord &&
            (identical(other.uid, uid) || other.uid == uid) &&
            (identical(other.fullName, fullName) ||
                other.fullName == fullName) &&
            (identical(other.dob, dob) || other.dob == dob) &&
            (identical(other.gender, gender) || other.gender == gender) &&
            (identical(other.occupation, occupation) ||
                other.occupation == occupation) &&
            (identical(other.province, province) ||
                other.province == province) &&
            (identical(other.district, district) ||
                other.district == district) &&
            (identical(other.municipality, municipality) ||
                other.municipality == municipality) &&
            (identical(other.ward, ward) || other.ward == ward) &&
            (identical(other.tole, tole) || other.tole == tole) &&
            (identical(other.documentType, documentType) ||
                other.documentType == documentType) &&
            (identical(other.documentNumber, documentNumber) ||
                other.documentNumber == documentNumber) &&
            (identical(other.institution, institution) ||
                other.institution == institution) &&
            (identical(other.status, status) || other.status == status) &&
            const DeepCollectionEquality().equals(other._reasons, _reasons) &&
            (identical(other.confidence, confidence) ||
                other.confidence == confidence) &&
            (identical(other.photoAttached, photoAttached) ||
                other.photoAttached == photoAttached) &&
            (identical(other.submittedAt, submittedAt) ||
                other.submittedAt == submittedAt) &&
            (identical(other.decidedAt, decidedAt) ||
                other.decidedAt == decidedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        uid,
        fullName,
        dob,
        gender,
        occupation,
        province,
        district,
        municipality,
        ward,
        tole,
        documentType,
        documentNumber,
        institution,
        status,
        const DeepCollectionEquality().hash(_reasons),
        confidence,
        photoAttached,
        submittedAt,
        decidedAt
      ]);

  @override
  String toString() {
    return 'KycRecord(uid: $uid, fullName: $fullName, dob: $dob, gender: $gender, occupation: $occupation, province: $province, district: $district, municipality: $municipality, ward: $ward, tole: $tole, documentType: $documentType, documentNumber: $documentNumber, institution: $institution, status: $status, reasons: $reasons, confidence: $confidence, photoAttached: $photoAttached, submittedAt: $submittedAt, decidedAt: $decidedAt)';
  }
}

/// @nodoc
abstract mixin class _$KycRecordCopyWith<$Res>
    implements $KycRecordCopyWith<$Res> {
  factory _$KycRecordCopyWith(
          _KycRecord value, $Res Function(_KycRecord) _then) =
      __$KycRecordCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String uid,
      String fullName,
      @NullableTimestampConverter() DateTime? dob,
      String? gender,
      String? occupation,
      String? province,
      String? district,
      String? municipality,
      int? ward,
      String? tole,
      IdDocumentType documentType,
      String documentNumber,
      String? institution,
      KycStatus status,
      List<String> reasons,
      double confidence,
      bool photoAttached,
      @TimestampConverter() DateTime submittedAt,
      @NullableTimestampConverter() DateTime? decidedAt});
}

/// @nodoc
class __$KycRecordCopyWithImpl<$Res> implements _$KycRecordCopyWith<$Res> {
  __$KycRecordCopyWithImpl(this._self, this._then);

  final _KycRecord _self;
  final $Res Function(_KycRecord) _then;

  /// Create a copy of KycRecord
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? uid = null,
    Object? fullName = null,
    Object? dob = freezed,
    Object? gender = freezed,
    Object? occupation = freezed,
    Object? province = freezed,
    Object? district = freezed,
    Object? municipality = freezed,
    Object? ward = freezed,
    Object? tole = freezed,
    Object? documentType = null,
    Object? documentNumber = null,
    Object? institution = freezed,
    Object? status = null,
    Object? reasons = null,
    Object? confidence = null,
    Object? photoAttached = null,
    Object? submittedAt = null,
    Object? decidedAt = freezed,
  }) {
    return _then(_KycRecord(
      uid: null == uid
          ? _self.uid
          : uid // ignore: cast_nullable_to_non_nullable
              as String,
      fullName: null == fullName
          ? _self.fullName
          : fullName // ignore: cast_nullable_to_non_nullable
              as String,
      dob: freezed == dob
          ? _self.dob
          : dob // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      gender: freezed == gender
          ? _self.gender
          : gender // ignore: cast_nullable_to_non_nullable
              as String?,
      occupation: freezed == occupation
          ? _self.occupation
          : occupation // ignore: cast_nullable_to_non_nullable
              as String?,
      province: freezed == province
          ? _self.province
          : province // ignore: cast_nullable_to_non_nullable
              as String?,
      district: freezed == district
          ? _self.district
          : district // ignore: cast_nullable_to_non_nullable
              as String?,
      municipality: freezed == municipality
          ? _self.municipality
          : municipality // ignore: cast_nullable_to_non_nullable
              as String?,
      ward: freezed == ward
          ? _self.ward
          : ward // ignore: cast_nullable_to_non_nullable
              as int?,
      tole: freezed == tole
          ? _self.tole
          : tole // ignore: cast_nullable_to_non_nullable
              as String?,
      documentType: null == documentType
          ? _self.documentType
          : documentType // ignore: cast_nullable_to_non_nullable
              as IdDocumentType,
      documentNumber: null == documentNumber
          ? _self.documentNumber
          : documentNumber // ignore: cast_nullable_to_non_nullable
              as String,
      institution: freezed == institution
          ? _self.institution
          : institution // ignore: cast_nullable_to_non_nullable
              as String?,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as KycStatus,
      reasons: null == reasons
          ? _self._reasons
          : reasons // ignore: cast_nullable_to_non_nullable
              as List<String>,
      confidence: null == confidence
          ? _self.confidence
          : confidence // ignore: cast_nullable_to_non_nullable
              as double,
      photoAttached: null == photoAttached
          ? _self.photoAttached
          : photoAttached // ignore: cast_nullable_to_non_nullable
              as bool,
      submittedAt: null == submittedAt
          ? _self.submittedAt
          : submittedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      decidedAt: freezed == decidedAt
          ? _self.decidedAt
          : decidedAt // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

// dart format on
