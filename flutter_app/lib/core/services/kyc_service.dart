import 'package:firebase_database/firebase_database.dart';

import '../models/kyc.dart';
import 'kyc_verifier.dart';

class KycService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final KycVerifier _verifier = const KycVerifier();

  static Map<String, dynamic> _asMap(Object? value) =>
      _deepConvert(value) as Map<String, dynamic>;

  static Object? _deepConvert(Object? value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final e in value.entries) e.key.toString(): _deepConvert(e.value),
      };
    }
    if (value is List) return value.map(_deepConvert).toList();
    return value;
  }

  Stream<KycRecord?> watchKyc(String uid) {
    return _db.child('kyc/$uid').onValue.map((event) {
      if (!event.snapshot.exists) return null;
      return KycRecord.fromJson({'uid': uid, ..._asMap(event.snapshot.value)});
    });
  }

  /// Runs the automated engine, writes the record and the resulting status, and
  /// returns the decision so the UI can show the reasons immediately.
  ///
  /// The document photo is never part of [submission] that reaches the network:
  /// only whether one was attached. Real ID scans do not belong in a demo
  /// database — in production the image goes to encrypted storage and OCR runs
  /// ahead of this call.
  Future<KycDecision> submit(String uid, KycSubmission submission) async {
    final decision = _verifier.verify(submission);

    final record = KycRecord(
      uid: uid,
      fullName: submission.fullName,
      dob: submission.dob,
      gender: submission.gender,
      occupation: submission.occupation,
      province: submission.province,
      district: submission.district,
      municipality: submission.municipality,
      ward: submission.ward,
      tole: submission.tole,
      documentType: submission.documentType,
      documentNumber: submission.documentNumber,
      institution: submission.institution,
      status: decision.status,
      reasons: decision.reasons,
      confidence: decision.confidence,
      photoAttached: submission.photoAttached,
      submittedAt: DateTime.now(),
      decidedAt: decision.status == KycStatus.pending ? null : DateTime.now(),
    );

    await _db.child('kyc/$uid').set(record.toJson());
    // The user record carries the status so gating logic never has to join
    // against /kyc on every read.
    await _db.child('users/$uid/kycStatus').set(decision.status.name);

    return decision;
  }

  /// Operator override for the `pending` queue — the human step that, in
  /// production, sits behind an automated registry check.
  Future<void> decide(String uid, KycStatus status) async {
    await _db.child('kyc/$uid').update({
      'status': status.name,
      'decidedAt': ServerValue.timestamp,
    });
    await _db.child('users/$uid/kycStatus').set(status.name);
  }
}
