import 'package:freezed_annotation/freezed_annotation.dart';

part 'payment_mock.freezed.dart';

class PaymentMock {
  static const Map<String, String> providers = {
    'esewa': 'eSewa',
    'khalti': 'Khalti',
    'bank': 'Bank Transfer',
  };

  static const List<double> quickAmounts = [100, 200, 500, 1000, 2000];

  static Future<PaymentResult> process({
    required String provider,
    required double amount,
    required String userId,
  }) async {
    await Future.delayed(const Duration(seconds: 2)); // Simulate network

    // Always succeed for demo
    return PaymentResult(
      success: true,
      transactionId: 'MOCK_${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      provider: provider,
      timestamp: DateTime.now(),
    );
  }
}

@freezed
abstract class PaymentResult with _$PaymentResult {
  const factory PaymentResult({
    required bool success,
    required String transactionId,
    required double amount,
    required String provider,
    required DateTime timestamp,
    String? errorMessage,
  }) = _PaymentResult;
}
