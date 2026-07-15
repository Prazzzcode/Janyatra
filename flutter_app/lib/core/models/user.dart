import 'package:freezed_annotation/freezed_annotation.dart';

import 'converters.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// Named `AppUser` rather than `User` so screens can import both this and
/// `package:firebase_auth/firebase_auth.dart` (which exports its own `User`).
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String uid,
    required String name,
    required String phone,
    required UserType type,
    required double balance,
    @Default(<String>[]) List<String> cardUids,
    required UserSettings settings,
    @TimestampConverter() required DateTime createdAt,

    /// Emergency travel credit already spent and not yet repaid.
    @Default(0) double outstandingCredit,

    /// When the outstanding credit falls due. The card is suspended past this.
    @NullableTimestampConverter() DateTime? creditDueAt,

    /// Set when credit went unpaid past its due date: no further travel until
    /// the debt is cleared.
    @Default(false) bool suspended,

    /// Identity-verification state. Gates emergency credit and the higher
    /// balance limit; stored as a string so the enum can grow without a
    /// migration.
    @Default('unverified') String kycStatus,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) => _$AppUserFromJson(json);
}

/// Emergency travel credit, per the spec: Rs 100 advanced when the balance
/// cannot cover a fare, repaid as Rs 102 within 60 days, card suspended if not.
abstract class CreditPolicy {
  static const double limit = 100.0;
  static const double repayAmount = 102.0;
  static const int repayDays = 60;
}

/// Balance ceilings by verification tier. You cannot lend to, or hold much
/// money for, an account whose holder you have not identified.
abstract class KycLimits {
  static const double unverifiedBalanceCap = 2000.0;
  static const double verifiedBalanceCap = 100000.0;

  static double balanceCap(bool verified) =>
      verified ? verifiedBalanceCap : unverifiedBalanceCap;
}

extension AppUserKyc on AppUser {
  bool get isVerified => kycStatus == 'verified';

  /// The most this account may hold, given its verification tier.
  double get balanceCap => KycLimits.balanceCap(isVerified);

  /// Emergency credit requires a verified identity — that is the entire reason
  /// KYC exists in this product.
  bool get canUseCredit => isVerified;
}

@freezed
abstract class UserSettings with _$UserSettings {
  const factory UserSettings({
    @Default('ne') String language,
    @Default(false) bool darkMode,
    @Default(true) bool notificationsEnabled,
    @Default(true) bool sosEnabled,
  }) = _UserSettings;

  factory UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);
}

enum UserType {
  @JsonValue('student')
  student,
  @JsonValue('regular')
  regular,
  @JsonValue('senior')
  senior,
  @JsonValue('tourist')
  tourist,
}

extension UserTypeExt on UserType {
  String get labelEn => switch (this) {
        UserType.student => 'Student',
        UserType.regular => 'Regular',
        UserType.senior => 'Senior Citizen',
        UserType.tourist => 'Tourist',
      };

  String get labelNe => switch (this) {
        UserType.student => 'विद्यार्थी',
        UserType.regular => 'साधारण',
        UserType.senior => 'वरिष्ठ नागरिक',
        UserType.tourist => 'पर्यटक',
      };

  /// Multiplier applied to the raw fare: 0.5 means a 50% concession.
  double get fareMultiplier => switch (this) {
        UserType.student => 0.5,
        UserType.senior => 0.5,
        UserType.regular => 1.0,
        UserType.tourist => 1.0,
      };
}
