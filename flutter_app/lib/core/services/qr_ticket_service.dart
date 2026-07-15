import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:uuid/uuid.dart';

part 'qr_ticket_service.freezed.dart';

class QRTicketService {
  // Anyone who decompiles the app can read this and mint valid tickets. It is
  // acceptable for the offline demo; production must sign server-side and have
  // validators verify against a rotating key.
  static const String _secret = 'janyatra-demo-hmac-secret-2024-change-in-prod';
  static const _uuid = Uuid();

  static String generate({
    required String cardUid,
    required String userId,
    int validityMinutes = 60,
  }) {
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
