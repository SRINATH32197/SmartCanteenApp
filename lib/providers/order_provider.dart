import 'dart:io';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../services/bill_service.dart';
import 'menu_provider.dart';
import '../services/admin_logger.dart';
import '../models/user_model.dart';
import '../models/admin_action.dart';

/// Order Provider - Manages the complete order lifecycle
class OrderProvider with ChangeNotifier {
  Order? _currentOrder;
  Payment? _currentPayment;
  Bill? _currentBill;
  final List<Order> _orderHistory = [];

  // Need reference to Providers
  MenuProvider? _menuProvider;
  AdminLogger? _adminLogger;

  void updateProviders({
    required MenuProvider menuProvider,
    required AdminLogger adminLogger,
  }) {
    _menuProvider = menuProvider;
    _adminLogger = adminLogger;
  }

  // Bill database for QR verification (simulates backend)
  final Map<String, Bill> _billDatabase = {};

  Order? get currentOrder => _currentOrder;
  Payment? get currentPayment => _currentPayment;
  Bill? get currentBill => _currentBill;
  List<Order> get orderHistory => _orderHistory;

  /// Get count of orders placed today
  int get todayOrderCount {
    final now = DateTime.now();
    return _orderHistory.where((order) {
      return order.createdAt.year == now.year &&
          order.createdAt.month == now.month &&
          order.createdAt.day == now.day;
    }).length;
  }

  /// Get total revenue from today's orders
  double get todayRevenue {
    final now = DateTime.now();
    return _orderHistory
        .where((order) {
          return order.createdAt.year == now.year &&
              order.createdAt.month == now.month &&
              order.createdAt.day == now.day &&
              (order.status == OrderStatus.completed ||
                  order.status == OrderStatus.redeemed ||
                  order.status == OrderStatus.ready ||
                  order.status == OrderStatus.preparing ||
                  order.status == OrderStatus.paid);
        })
        .fold(0.0, (sum, order) => sum + order.total);
  }

  /// Get total completed orders today
  int get todayCompletedCount {
    final now = DateTime.now();
    return _orderHistory.where((order) {
      return order.createdAt.year == now.year &&
          order.createdAt.month == now.month &&
          order.createdAt.day == now.day &&
          (order.status == OrderStatus.completed ||
              order.status == OrderStatus.redeemed);
    }).length;
  }

  /// Step 5: Create Order (CRITICAL STEP)
  Future<Order> createOrder({
    required String userId,
    required String userName,
    required List<CartItem> cartItems,
  }) async {
    // Simulate API delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Convert cart items to order items
    final orderItems = cartItems.map((cartItem) {
      return OrderItem(
        itemId: cartItem.menuItem.itemId,
        name: cartItem.menuItem.name,
        price: cartItem.menuItem.price,
        quantity: cartItem.quantity,
        isVeg: cartItem.menuItem.isVeg,
      );
    }).toList();

    // Calculate totals
    final subtotal = orderItems.fold<double>(
      0,
      (sum, item) => sum + item.totalPrice,
    );
    final tax = subtotal * 0.05; // 5% tax
    final total = subtotal + tax;

    // Generate unique order ID
    final orderId = _generateOrderId();

    // Create order
    _currentOrder = Order(
      orderId: orderId,
      userId: userId,
      userName: userName,
      items: orderItems,
      subtotal: subtotal,
      tax: tax,
      total: total,
      status: OrderStatus.pendingPayment,
      createdAt: DateTime.now(),
    );

    // Reduce stock for each item
    if (_menuProvider != null) {
      for (var item in cartItems) {
        _menuProvider!.reduceStock(item.menuItem.itemId, item.quantity);
      }
    }

    notifyListeners();
    return _currentOrder!;
  }

  /// Step 6: Generate QR for Payment
  String generatePaymentQR(Order order) {
    // In real app, this would generate actual UPI QR
    // Format: upi://pay?pa=merchant@upi&pn=Canteen&am=100&cu=INR&tn=Order123
    final qrData =
        'ORDER:${order.orderId}:AMOUNT:${order.total}:TIME:${DateTime.now().millisecondsSinceEpoch}';

    _currentOrder = order.copyWith(qrCode: qrData);
    // Not calling notifyListeners() here - called from initState
    // Provider update happens when payment is processed

    return qrData;
  }

  /// Step 7 & 8: Process Payment and Verify
  Future<Payment> processPayment({
    required String orderId,
    required double amount,
    required PaymentMethod method,
    String? upiId,
  }) async {
    // Create payment record
    final paymentId = _generatePaymentId();

    _currentPayment = Payment(
      paymentId: paymentId,
      orderId: orderId,
      amount: amount,
      method: method,
      status: PaymentStatus.processing,
      createdAt: DateTime.now(),
      upiId: upiId,
    );

    notifyListeners();

    // Simulate payment processing
    await Future.delayed(const Duration(seconds: 2));

    // Simulate payment success (in real app, verify with payment gateway)
    _currentPayment = _currentPayment!.copyWith(
      status: PaymentStatus.success,
      completedAt: DateTime.now(),
      transactionId: _generateTransactionId(),
    );

    // Update order status to PAID
    if (_currentOrder != null) {
      _currentOrder = _currentOrder!.copyWith(
        status: OrderStatus.paid,
        paidAt: DateTime.now(),
        paymentId: paymentId,
      );
    }

    notifyListeners();
    return _currentPayment!;
  }

  /// Step 9: Generate Bill with HMAC Signature
  Future<Bill> generateBill(Order order) async {
    await Future.delayed(const Duration(milliseconds: 500));

    final billId = _generateBillId();

    // Create bill without signature first
    final billWithoutSignature = Bill(
      billId: billId,
      orderId: order.orderId,
      userId: order.userId,
      userName: order.userName,
      items: order.items,
      subtotal: order.subtotal,
      tax: order.tax,
      total: order.total,
      generatedAt: DateTime.now(),
      qrCode: '', // Will be set after signature
      canteenId: 'CANTEEN_001',
      paymentMethod: PaymentMethod.upi,
    );

    // Generate HMAC-SHA256 signature
    final signature = BillService.generateSignature(billWithoutSignature);

    // Generate secure QR payload
    final qrPayload = BillService.generateQRPayload(
      billWithoutSignature,
      signature,
    );

    // Create final bill with signature and QR
    _currentBill = billWithoutSignature.copyWith(
      signature: signature,
      qrCode: qrPayload,
    );

    // Store bill in database for verification
    _billDatabase[billId] = _currentBill!;

    // Update order with bill ID
    _currentOrder = order.copyWith(billId: billId);

    // Generate physical-style receipt image using Python script
    await _generateReceiptImage(_currentBill!);

    notifyListeners();
    return _currentBill!;
  }

  /// Step 11: Update order status to PREPARING
  Future<void> startPreparation(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (_currentOrder?.orderId == orderId) {
      _currentOrder = _currentOrder!.copyWith(
        status: OrderStatus.preparing,
        preparedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  /// Step 12: Mark order as READY
  Future<void> markOrderReady(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (_currentOrder?.orderId == orderId) {
      _currentOrder = _currentOrder!.copyWith(
        status: OrderStatus.ready,
        readyAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  /// Step 13 & 14: Verify and Redeem Order (ONE-TIME) with Signature Verification
  Future<BillVerificationResult> verifyAndRedeemBill({
    required String qrPayload,
    required String staffId,
    String? staffName,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Parse QR payload
    final payload = BillService.parseQRPayload(qrPayload);
    if (payload == null) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Invalid QR code format',
      );
    }

    // Extract bill ID
    final billId = payload['billId'] as String?;
    if (billId == null) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Bill ID not found in QR code',
      );
    }

    // Get bill from database
    final bill = _billDatabase[billId];
    if (bill == null) {
      return BillVerificationResult(
        isValid: false,
        errorMessage: 'Bill not found',
      );
    }

    // Verify bill using BillService
    final verificationResult = BillService.verifyBillFromQR(qrPayload, bill);

    if (!verificationResult.isValid) {
      return verificationResult;
    }

    // Redeem bill (ONE-TIME)
    final redeemedBill = bill.copyWith(
      isRedeemed: true,
      redeemedAt: DateTime.now(),
      redeemedByStaffId: staffId,
      redeemedByStaffName: staffName,
    );

    // Update bill in database
    _billDatabase[billId] = redeemedBill;

    // Update current bill if it's the same
    if (_currentBill?.billId == billId) {
      _currentBill = redeemedBill;
    }

    // Update order status
    if (_currentOrder?.billId == billId) {
      _currentOrder = _currentOrder!.copyWith(
        status: OrderStatus.redeemed,
        redeemedAt: DateTime.now(),
        redeemedByStaffId: staffId,
      );
    }

    notifyListeners();

    // Log the redemption
    if (_adminLogger != null) {
      _adminLogger!.logAction(
        admin: User(
          userId: staffId,
          name: staffName ?? 'Staff',
          collegeId: 'STAFF',
          phone: '',
          role: UserRole.staff,
          createdAt: DateTime.now(),
        ),
        actionType: AdminActionType.redeemedBill,
        targetId: billId,
      );
    }

    return BillVerificationResult(isValid: true, bill: redeemedBill);
  }

  /// Get bill by ID (for verification)
  Bill? getBill(String billId) {
    return _billDatabase[billId];
  }

  /// Get all bills (for admin dashboard)
  List<Bill> getAllBills() {
    return _billDatabase.values.toList();
  }

  /// Update order status (for admin/kitchen)
  void updateOrderStatus(String orderId, OrderStatus newStatus) {
    if (_currentOrder != null && _currentOrder!.orderId == orderId) {
      _currentOrder = _currentOrder!.copyWith(status: newStatus);
    }

    final index = _orderHistory.indexWhere((o) => o.orderId == orderId);
    if (index != -1) {
      _orderHistory[index] = _orderHistory[index].copyWith(status: newStatus);
    }

    notifyListeners();

    // Log the action
    if (_adminLogger != null) {
      _adminLogger!.logAction(
        admin: User(
          userId: 'ADMIN_001',
          name: 'Admin',
          collegeId: 'ADMIN',
          phone: '',
          role: UserRole.admin,
          createdAt: DateTime.now(),
        ),
        actionType: AdminActionType.changedOrderStatus,
        targetId: orderId,
        details: {'newStatus': newStatus.toString()},
      );
    }
  }

  /// Step 15: Complete Order
  Future<void> completeOrder(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 300));

    if (_currentOrder?.orderId == orderId) {
      _currentOrder = _currentOrder!.copyWith(
        status: OrderStatus.completed,
        completedAt: DateTime.now(),
      );

      // Add to history
      _orderHistory.insert(0, _currentOrder!);

      notifyListeners();
    }
  }

  /// Clear current order session
  void clearCurrentOrder() {
    _currentOrder = null;
    _currentPayment = null;
    _currentBill = null;
    notifyListeners();
  }

  /// Helper: Generate Order ID
  String _generateOrderId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999);
    return 'ORD${timestamp.toString().substring(7)}$random';
  }

  /// Helper: Generate Payment ID
  String _generatePaymentId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999);
    return 'PAY${timestamp.toString().substring(7)}$random';
  }

  /// Helper: Generate Bill ID
  String _generateBillId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(9999);
    return 'BILL${timestamp.toString().substring(7)}$random';
  }

  /// Helper: Generate Transaction ID
  String _generateTransactionId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = Random().nextInt(999999);
    return 'TXN$timestamp$random';
  }

  /// Generate physical-style receipt image using Python (Desktop/Mobile only)
  Future<void> _generateReceiptImage(Bill bill) async {
    // Skip receipt generation on web platform (Process.run not supported)
    if (kIsWeb) {
      debugPrint('Receipt generation skipped - not available on web platform');
      return;
    }

    try {
      final scriptPath = 'scripts/receipt_generator.py';
      final outputPath = 'receipt_${bill.billId}.png';

      final billJson = jsonEncode(bill.toJson());

      // Execute Python script with bill data as argument
      final result = await Process.run('python', [
        scriptPath,
        '--data',
        billJson,
        '--output',
        outputPath,
      ]);

      if (result.exitCode == 0) {
        debugPrint('Receipt image generated: $outputPath');
      } else {
        debugPrint('Failed to generate receipt: ${result.stderr}');
      }
    } catch (e) {
      debugPrint('Error calling receipt generator: $e');
    }
  }
}
