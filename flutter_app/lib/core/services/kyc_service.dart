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

  /// Files a verification request. The on-device engine still runs — but ONLY
  /// to give the passenger immediate feedback on obvious problems. Its verdict
  /// is NOT authoritative: the record is always stored as `pending`, and an
  /// operator (or an automated registry check in production) makes the real
  /// decision from the dashboard. A client cannot verify itself.
  ///
  /// This is enforced twice over:
  ///  * the database rules reject any client-written status other than
  ///    'pending', and make `/users/$uid/kycStatus` server-owned;
  ///  * this method never writes `/users/$uid/kycStatus` at all.
  ///
  /// The document photo is never part of [submission] that reaches the network:
  /// only whether one was attached. Real ID scans do not belong in the database
  /// — in production the image goes to encrypted storage and OCR runs ahead of
  /// this call.
  Future<KycDecision> submit(String uid, KycSubmission submission) async {
    final engine = _verifier.verify(submission);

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
      // Always pending on the wire — the server owns the decision.
      status: KycStatus.pending,
      reasons: engine.reasons,
      confidence: engine.confidence,
      photoAttached: submission.photoAttached,
      submittedAt: DateTime.now(),
      decidedAt: null,
    );

    await _db.child('kyc/$uid').set(record.toJson());

    // The engine's reasons are surfaced to the passenger, but the returned
    // status is pending: the operator dashboard confirms it.
    return KycDecision(
      status: KycStatus.pending,
      reasons: engine.reasons,
      confidence: engine.confidence,
    );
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
