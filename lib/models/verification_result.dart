import '../models/order_model.dart';

/// Verification Result Model
class VerificationResult {
  final bool isValid;
  final String? errorMessage;
  final Bill? bill;
  final DateTime verifiedAt;

  VerificationResult({
    required this.isValid,
    this.errorMessage,
    this.bill,
    DateTime? verifiedAt,
  }) : verifiedAt = verifiedAt ?? DateTime.now();

  bool get isError => !isValid;

  String get displayMessage {
    if (isValid) {
      return 'Bill verified successfully!';
    }
    return errorMessage ?? 'Verification failed';
  }
}
