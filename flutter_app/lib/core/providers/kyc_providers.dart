import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/kyc.dart';
import '../services/kyc_service.dart';
import 'data_providers.dart';

final kycServiceProvider = Provider((ref) => KycService());

/// The signed-in user's verification record, if they have submitted one.
final kycRecordProvider = StreamProvider<KycRecord?>((ref) {
  final uid = ref.watch(currentUserProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(kycServiceProvider).watchKyc(uid);
});

/// The verification status, read from the user record (not the /kyc node), so
/// gating never has to wait on a second stream.
final kycStatusProvider = Provider<KycStatus>((ref) {
  final raw = ref.watch(currentUserProvider).value?.kycStatus ?? 'unverified';
  return KycStatus.values.firstWhere(
    (s) => s.name == raw,
    orElse: () => KycStatus.unverified,
  );
});
