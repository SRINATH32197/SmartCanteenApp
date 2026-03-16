import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../models/order_model.dart';

/// Bill Service - Handles bill signing, verification, and QR payload generation
class BillService {
  // Secret key for HMAC signing (in production, use environment variable)
  static const String _secretKey = 'CANTEEN_SECRET_KEY_2024_SECURE';

  // QR expiry time (24 hours)
  static const int _qrExpiryHours = 24;

  /// Generate HMAC-SHA256 signature for a bill
  static String generateSignature(Bill bill) {
    // Create payload string from bill data
    final payload = _createPayloadString(bill);

    // Generate HMAC-SHA256
    final key = utf8.encode(_secretKey);
    final bytes = utf8.encode(payload);
    final hmac = Hmac(sha256, key);
    final digest = hmac.convert(bytes);

    return digest.toString();
  }

  /// Verify HMAC signature
  static bool verifySignature(Bill bill, String signature) {
    final expectedSignature = generateSignature(bill);
    return expectedSignature == signature;
  }

  /// Generate secure QR payload with COMPLETE bill data
  static String generateQRPayload(Bill bill, String signature) {
    final payload = {
      'billId': bill.billId,
      'orderId': bill.orderId,
      'userId': bill.userId,
      'userName': bill.userName,
      'canteenId': bill.canteenId,
      // Complete order items with all details
      'items': bill.items
          .map(
            (item) => {
              'itemId': item.itemId,
              'name': item.name,
              'price': item.price,
              'quantity': item.quantity,
              'isVeg': item.isVeg,
            },
          )
          .toList(),
      'subtotal': bill.subtotal,
      'tax': bill.tax,
      'total': bill.total,
      'timestamp': bill.generatedAt.millisecondsSinceEpoch,
      'paymentMethod': bill.paymentMethod.toString(),
      'signature': signature,
    };

    return jsonEncode(payload);
  }

  /// Parse QR payload
  static Map<String, dynamic>? parseQRPayload(String qrData) {
    try {
      return jsonDecode(qrData) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Validate QR timestamp (prevent expired QR codes)
  static bool isQRValid(int timestamp) {
    final qrTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    final now = DateTime.now();
    final difference = now.difference(qrTime);

    return difference.inHours < _qrExpiryHours;
  }

  /// Create payload string for signing (includes ALL bill data for tamper-proof verification)
  static String _createPayloadString(Bill bill) {
    // Create comprehensive payload including all items
    final itemsString = bill.items
        .map(
          (item) =>
              '${item.itemId}:${item.name}:${item.price}:${item.quantity}',
        )
        .join('|');

    return '${bill.billId}|${bill.orderId}|${bill.userName}|$itemsString|${bill.subtotal}|${bill.tax}|${bill.total}|${bill.generatedAt.millisecondsSinceEpoch}';
  }

  /// Verify bill from QR payload
  static BillVerificationResult verifyBillFromQR(String qrPayload, Bill bill) {
    // Parse QR payload
    final payload = parseQRPayload(qrPayload);
    if (payload == null) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Invalid QR code format',
      );
    }

    // Extract data
    final billId = payload['billId'] as String?;
    final orderId = payload['orderId'] as String?;
    final total = payload['total'] as num?;
    final timestamp = payload['timestamp'] as int?;
    final signature = payload['signature'] as String?;

    // Validate required fields
    if (billId == null ||
        orderId == null ||
        total == null ||
        timestamp == null ||
        signature == null) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Missing required fields in QR code',
      );
    }

    // Check if QR is expired
    if (!isQRValid(timestamp)) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'QR code has expired (>24 hours old)',
      );
    }

    // Verify bill ID matches
    if (billId != bill.billId) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Bill ID mismatch',
      );
    }

    // Verify signature
    if (!verifySignature(bill, signature)) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Invalid signature - QR code may be tampered',
      );
    }

    // Check if already redeemed
    if (bill.isRedeemed) {
      return BillVerificationResult(
        isValid: false,
        errorMessage:
            'Bill already redeemed at ${_formatDateTime(bill.redeemedAt!)}',
        bill: bill,
      );
    }

    // All checks passed
    return BillVerificationResult(isValid: true, bill: bill);
  }

  /// Format DateTime for display
  static String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

/// Bill Verification Result Model
class BillVerificationResult {
  final bool isValid;
  final String? errorMessage;
  final Bill? bill;

  BillVerificationResult({required this.isValid, this.errorMessage, this.bill});
}
