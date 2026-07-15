import 'package:flutter/services.dart';

/// Input rules in one place, so a field cannot be *nearly* validated.
///
/// Two layers, and both are needed:
///  * a formatter, which stops the wrong character being typed at all;
///  * a validator, which catches what a formatter cannot express (too short,
///    out of range, all spaces).
///
/// `keyboardType` is neither. It only picks which on-screen keyboard appears —
/// on web, on desktop, or with a Bluetooth keyboard it constrains nothing, which
/// is exactly how letters ended up in the phone field.
abstract class Validators {
  // ---------------------------------------------------------------- phone

  /// Nepali mobile numbers are ten digits and begin with 9.
  static const phoneLength = 10;

  static final phoneFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(phoneLength),
  ];

  static String? phone(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your phone number';
    if (v.length != phoneLength) return 'A phone number is $phoneLength digits';
    if (!v.startsWith('9')) return 'Nepali mobile numbers start with 9';
    return null;
  }

  // ------------------------------------------------------------------ OTP

  static const otpLength = 6;

  static final otpFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(otpLength),
  ];

  static String? otp(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter the code we sent you';
    if (v.length != otpLength) return 'The code is $otpLength digits';
    return null;
  }

  // ----------------------------------------------------------------- name

  static const nameMaxLength = 50;

  /// Latin letters, Devanagari, spaces, and the punctuation that appears in
  /// real Nepali names. Digits and symbols are not names.
  static final nameFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(
      RegExp(r"[A-Za-zऀ-ॿ\s.'-]"),
    ),
    LengthLimitingTextInputFormatter(nameMaxLength),
  ];

  static String? name(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter your name';
    if (v.length < 2) return 'That name is too short';
    return null;
  }

  // --------------------------------------------------------------- amount

  static const minTopUp = 10.0;
  static const maxTopUp = 25000.0;

  /// Whole rupees. Nobody tops up ₨100.50, and allowing a decimal point invites
  /// "100.5.5" and a parse failure.
  static final amountFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(6),
  ];

  static String? amount(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter an amount';

    final parsed = double.tryParse(v);
    if (parsed == null) return 'Enter a valid amount';
    if (parsed < minTopUp) {
      return 'Minimum top-up is रु ${minTopUp.toStringAsFixed(0)}';
    }
    if (parsed > maxTopUp) {
      return 'Maximum top-up is रु ${maxTopUp.toStringAsFixed(0)}';
    }
    return null;
  }

  // ------------------------------------------------------------- card UID

  static const cardUidMin = 8;
  static const cardUidMax = 20;

  /// Mifare UIDs are uppercase hex.
  static final cardUidFormatters = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F]')),
    LengthLimitingTextInputFormatter(cardUidMax),
    TextInputFormatter.withFunction(
      (_, next) => next.copyWith(text: next.text.toUpperCase()),
    ),
  ];

  static String? cardUid(String? value) {
    final v = (value ?? '').trim();
    if (v.isEmpty) return 'Enter the card UID';
    if (v.length < cardUidMin) {
      return 'A card UID is at least $cardUidMin hex characters';
    }
    return null;
  }

  // ------------------------------------------------------------ free text

  static const noteMaxLength = 500;

  /// A complaint or an incident note. Capped so one passenger cannot paste a
  /// novel into the operator's queue, but otherwise unconstrained — people must
  /// be able to describe what happened to them in their own words.
  static final noteFormatters = <TextInputFormatter>[
    LengthLimitingTextInputFormatter(noteMaxLength),
  ];

  static String? note(String? value, {int min = 4}) {
    final v = (value ?? '').trim();
    if (v.length < min) return 'Please describe what happened';
    return null;
  }
}
