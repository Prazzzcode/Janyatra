import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uuid/uuid.dart';

part 'qr_ticket_service.freezed.dart';

class QRTicketService {
  /// The HMAC key is injected at build time and is NEVER committed to source:
  ///
  ///   flutter run --dart-define=QR_HMAC_SECRET=<64+ random bytes, base64>
  ///
  /// If it is absent the service refuses to sign or verify, rather than falling
  /// back to a hardcoded key that anyone who decompiled the app could read and
  /// use to mint tickets for any card.
  ///
  /// NOTE: an offline HMAC ticket is inherently only as strong as this shared
  /// key. For production the ticket must be signed server-side (or with an
  /// asymmetric key whose private half never ships in the app) and validators
  /// must verify against a rotating key. This build-time define removes the
  /// committed-secret problem; it does not replace server-side signing.
  static const String _envSecret = String.fromEnvironment('QR_HMAC_SECRET');

  /// Test-only injection point. NEVER set this in production code — production
  /// must supply the key with --dart-define. It exists only so unit tests can
  /// exercise signing without a hardcoded key shipping in the app.
  @visibleForTesting
  static String? debugSecretOverride;

  static String get _secret => debugSecretOverride ?? _envSecret;

  static bool get isConfigured => _secret.length >= 16;

  static const _uuid = Uuid();

  static String generate({
    required String cardUid,
    required String userId,
    int validityMinutes = 60,
  }) {
    if (!isConfigured) {
      throw StateError(
        'QR signing is not configured. Build with '
        '--dart-define=QR_HMAC_SECRET=<secret> to enable offline tickets.',
      );
    }
    final expiry = DateTime.now().add(Duration(minutes: validityMinutes));
    final payload = <String, dynamic>{
      'uid': cardUid,
      'user': userId,
      'exp': expiry.millisecondsSinceEpoch,
      'type': 'offline_ticket',
      'v': 1,
      'nonce': _uuid.v4(),
    };

    return jsonEncode({'p': payload, 's': _sign(payload)});
  }

  static ValidationResult validate(String qrData) {
    if (!isConfigured) {
      return const ValidationResult(
          valid: false, reason: 'QR verification not configured');
    }
    try {
      final data = jsonDecode(qrData) as Map<String, dynamic>;
      final payload = Map<String, dynamic>.from(data['p'] as Map);
      final signature = data['s'] as String;

      if (signature != _sign(payload)) {
        return const ValidationResult(valid: false, reason: 'Invalid signature');
      }

      final exp = (payload['exp'] as num).toInt();
      if (exp < DateTime.now().millisecondsSinceEpoch) {
        return const ValidationResult(valid: false, reason: 'Ticket expired');
      }

      return ValidationResult(
        valid: true,
        cardUid: payload['uid'] as String,
        userId: payload['user'] as String,
        expiresAt: DateTime.fromMillisecondsSinceEpoch(exp),
      );
    } catch (_) {
      return const ValidationResult(valid: false, reason: 'Invalid QR format');
    }
  }

  /// Signs over a key-sorted encoding so that a payload which survives a
  /// decode/encode round trip always produces the same signature, regardless of
  /// the key order the QR happened to be written in.
  static String _sign(Map<String, dynamic> payload) {
    final sortedKeys = payload.keys.toList()..sort();
    final canonical = jsonEncode({
      for (final key in sortedKeys) key: payload[key],
    });
    return Hmac(sha256, utf8.encode(_secret))
        .convert(utf8.encode(canonical))
        .toString();
  }
}

@freezed
abstract class ValidationResult with _$ValidationResult {
  const factory ValidationResult({
    required bool valid,
    String? reason,
    String? cardUid,
    String? userId,
    DateTime? expiresAt,
  }) = _ValidationResult;
}
