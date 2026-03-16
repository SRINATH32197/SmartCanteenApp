import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/theme_config.dart';
import '../../services/bill_service.dart';
import '../../models/order_model.dart';

class BillVerificationScreen extends StatelessWidget {
  final BillVerificationResult verificationResult;

  const BillVerificationScreen({super.key, required this.verificationResult});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Bill Details'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: verificationResult.isValid && verificationResult.bill != null
          ? _buildFullBillDetails(context)
          : _buildErrorView(context),
    );
  }

  Widget _buildFullBillDetails(BuildContext context) {
    final bill = verificationResult.bill!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // QR Code Display
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: LuxuryTheme.pureWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: LuxuryTheme.ngpBlue, width: 2),
              boxShadow: LuxuryTheme.softShadow,
            ),
            child: Column(
              children: [
                const Text(
                  'Bill Details',
                  style: TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),

                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: LuxuryTheme.pureBlack,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: QrImageView(
                    data: bill.qrCode,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                  ),
                ),

                const SizedBox(height: 24),

                // Bill ID
                _buildInfoRow('Bill ID', bill.billId, isHighlight: true),
                const SizedBox(height: 12),

                // Order ID
                _buildInfoRow('Order ID', bill.orderId, isHighlight: true),
                const SizedBox(height: 12),

                // Customer Name
                _buildInfoRow('Customer', bill.userName),
                const SizedBox(height: 24),

                // Divider
                Container(height: 1, color: LuxuryTheme.lightBorder),
                const SizedBox(height: 16),

                // Items Header
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Order Items',
                    style: TextStyle(
                      color: LuxuryTheme.ngpBlue,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Items List
                ...bill.items.map((item) => _buildItemRow(item)),

                const SizedBox(height: 16),
                Container(height: 1, color: LuxuryTheme.darkBorder),
                const SizedBox(height: 16),

                // Subtotal
                _buildInfoRow(
                  'Subtotal',
                  '₹${bill.subtotal.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 12),

                // Tax
                _buildInfoRow('Tax (5%)', '₹${bill.tax.toStringAsFixed(2)}'),
                const SizedBox(height: 16),

                // Total
                _buildInfoRow(
                  'Total',
                  '₹${bill.total.toStringAsFixed(2)}',
                  isTotal: true,
                ),

                const SizedBox(height: 24),

                // Payment Status
                _buildStatusBadge('Payment', 'PAID', LuxuryTheme.success),
                const SizedBox(height: 12),

                // Redemption Status
                _buildStatusBadge(
                  'Status',
                  bill.isRedeemed ? 'REDEEMED' : 'PENDING',
                  bill.isRedeemed ? LuxuryTheme.info : LuxuryTheme.warning,
                ),

                if (bill.isRedeemed && bill.redeemedAt != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    'Redeemed: ${_formatDateTime(bill.redeemedAt!)}',
                    style: const TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 12),
                Text(
                  'Generated: ${_formatDateTime(bill.generatedAt)}',
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Close Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: LuxuryTheme.ngpBlue,
                foregroundColor: LuxuryTheme.pureWhite,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Close',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Error Icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: LuxuryTheme.error.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: LuxuryTheme.error, width: 3),
              ),
              child: const Icon(
                Icons.error_outline,
                size: 70,
                color: LuxuryTheme.error,
              ),
            ),

            const SizedBox(height: 32),

            // Error Title
            const Text(
              'Verification Failed',
              style: TextStyle(
                color: LuxuryTheme.error,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // Error Message
            if (verificationResult.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: LuxuryTheme.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: LuxuryTheme.error, width: 1),
                ),
                child: Text(
                  verificationResult.errorMessage!,
                  style: const TextStyle(
                    color: LuxuryTheme.error,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            const SizedBox(height: 32),

            // Close Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LuxuryTheme.ngpBlue,
                  foregroundColor: LuxuryTheme.pureWhite,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    bool isHighlight = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: isTotal ? LuxuryTheme.ngpBlue : LuxuryTheme.mediumGray,
            fontSize: isTotal ? 18 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: isTotal
                ? LuxuryTheme.ngpBlue
                : (isHighlight ? LuxuryTheme.pureBlack : LuxuryTheme.pureBlack),
            fontSize: isTotal ? 20 : 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildItemRow(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Veg/Non-veg indicator
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(
                color: item.isVeg ? Colors.green : Colors.red,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Icon(
              Icons.circle,
              size: 6,
              color: item.isVeg ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(width: 8),

          // Item name and quantity
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: LuxuryTheme.pureBlack,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${item.quantity} × ₹${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: LuxuryTheme.mediumGray,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // Item total
          Text(
            '₹${item.totalPrice.toStringAsFixed(2)}',
            style: const TextStyle(
              color: LuxuryTheme.pureBlack,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String label, String status, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: LuxuryTheme.mediumGray, fontSize: 14),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: color, width: 1),
          ),
          child: Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

