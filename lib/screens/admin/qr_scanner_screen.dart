import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
import '../../config/theme_config.dart';
import '../../providers/order_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_logger.dart';
import '../../models/admin_action.dart';
import 'bill_verification_screen.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  MobileScannerController cameraController = MobileScannerController();
  bool _isProcessing = false;

  @override
  void dispose() {
    cameraController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LuxuryTheme.backgroundGray,
      appBar: AppBar(
        title: const Text('Scan Bill QR Code'),
        backgroundColor: LuxuryTheme.pureWhite,
        foregroundColor: LuxuryTheme.pureBlack,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: LuxuryTheme.ngpBlue),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              cameraController.torchEnabled ? Icons.flash_on : Icons.flash_off,
              color: LuxuryTheme.ngpBlue,
            ),
            onPressed: () => cameraController.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Camera View
          MobileScanner(
            controller: cameraController,
            onDetect: (capture) {
              if (_isProcessing) return;

              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _handleQRCode(barcode.rawValue!);
                  break;
                }
              }
            },
          ),

          // Scan Frame Overlay
          Center(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                border: Border.all(color: LuxuryTheme.ngpBlue, width: 3),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Instructions
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 32),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: LuxuryTheme.pureWhite.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(LuxuryTheme.radiusM),
                border: Border.all(color: LuxuryTheme.ngpBlue, width: 1),
                boxShadow: LuxuryTheme.softShadow,
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.qr_code_scanner,
                    color: LuxuryTheme.ngpBlue,
                    size: 40,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Align QR code within the frame',
                    style: TextStyle(
                      color: LuxuryTheme.pureBlack,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'The bill will be verified automatically',
                    style: TextStyle(
                      color: LuxuryTheme.mediumGray,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          // Processing Indicator
          if (_isProcessing)
            Container(
              color: Colors.black.withValues(alpha: 0.7),
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: LuxuryTheme.ngpBlue),
                    SizedBox(height: 16),
                    Text(
                      'Verifying bill...',
                      style: TextStyle(
                        color: LuxuryTheme.pureWhite,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleQRCode(String qrData) async {
    setState(() {
      _isProcessing = true;
    });

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final adminLogger = Provider.of<AdminLogger>(context, listen: false);
      final currentUser = authProvider.currentUser;

      // Verify and redeem bill
      final result = await orderProvider.verifyAndRedeemBill(
        qrPayload: qrData,
        staffId: currentUser?.userId ?? 'UNKNOWN',
        staffName: currentUser?.name ?? 'Unknown Staff',
      );

      // Log the redemption action
      if (result.isValid && currentUser != null && currentUser.isAdmin) {
        adminLogger.logAction(
          admin: currentUser,
          actionType: AdminActionType.redeemedBill,
          targetId: result.bill?.billId,
          details: {'orderId': result.bill?.orderId},
        );
      }

      if (mounted) {
        // Navigate to verification result screen
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BillVerificationScreen(verificationResult: result),
          ),
        );

        // Reset processing state
        setState(() {
          _isProcessing = false;
        });
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: LuxuryTheme.error,
          ),
        );
      }
    }
  }
}

