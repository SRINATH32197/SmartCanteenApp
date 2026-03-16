import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../config/theme_config.dart';
import '../../models/order_model.dart';

class BillDetailsScreen extends StatelessWidget {
  final Bill bill;

  const BillDetailsScreen({super.key, required this.bill});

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Bill Card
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
                  // Title
                  const Text(
                    'Bill Details',
                    style: TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),

                  // QR Code
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: LuxuryTheme.pureBlack,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: QrImageView(
                      data: bill.qrCode,
                      version: QrVersions.auto,
                      size: 220,
                      backgroundColor: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Bill ID
                  _buildInfoRow('Bill ID', bill.billId, isHighlight: true),
                  const SizedBox(height: 12),

                  // Order ID
                  _buildInfoRow('Order ID', bill.orderId, isHighlight: true),
                  const SizedBox(height: 24),

                  // Divider
                  Container(height: 1, color: LuxuryTheme.darkBorder),
                  const SizedBox(height: 20),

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
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: LuxuryTheme.ngpBlue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: LuxuryTheme.ngpBlue, width: 1),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            color: LuxuryTheme.ngpBlue,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '₹${bill.total.toStringAsFixed(2)}',
                          style: const TextStyle(
                            color: LuxuryTheme.ngpBlue,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Payment Status
                  _buildStatusBadge('PAID', LuxuryTheme.success),

                  const SizedBox(height: 16),

                  // Generated Time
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

            // Instructions
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: LuxuryTheme.pureWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: LuxuryTheme.lightBorder),
                boxShadow: LuxuryTheme.softShadow,
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: LuxuryTheme.ngpBlue,
                    size: 32,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Show this QR code to staff at pickup counter',
                    style: TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'QR code can only be scanned once',
                    style: TextStyle(
                      color: LuxuryTheme.warning,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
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
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: LuxuryTheme.mediumGray, fontSize: 14),
        ),
        Text(
          value,
          style: TextStyle(
            color: isHighlight ? LuxuryTheme.pureBlack : LuxuryTheme.pureBlack,
            fontSize: 14,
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

          // Item details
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

  Widget _buildStatusBadge(String status, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, color: color, size: 16),
          const SizedBox(width: 8),
          Text(
            status,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}

