/// Order Status Enum - represents all possible states in the order lifecycle
enum OrderStatus {
  /// Initial state when order is created but not paid
  pendingPayment,

  /// Payment completed and verified
  paid,

  /// Kitchen staff started preparing the food
  preparing,

  /// Food is ready for pickup
  ready,

  /// Order has been picked up (QR scanned)
  redeemed,

  /// Order lifecycle completed
  completed,

  /// Order was cancelled
  cancelled,

  /// Payment failed or timeout
  paymentFailed,
}

/// Payment Status Enum
enum PaymentStatus { pending, processing, success, failed, timeout }

/// Payment Method Enum
enum PaymentMethod { upi, card, netbanking, wallet }

/// Order Model - Core order data structure
class Order {
  final String orderId;
  final String userId;
  final String userName;
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? paidAt;
  final DateTime? preparedAt;
  final DateTime? readyAt;
  final DateTime? redeemedAt;
  final DateTime? completedAt;
  final String? billId;
  final String? qrCode;
  final String? paymentId;
  final String? redeemedByStaffId;

  Order({
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    this.status = OrderStatus.pendingPayment,
    required this.createdAt,
    this.paidAt,
    this.preparedAt,
    this.readyAt,
    this.redeemedAt,
    this.completedAt,
    this.billId,
    this.qrCode,
    this.paymentId,
    this.redeemedByStaffId,
  });

  Order copyWith({
    String? orderId,
    String? userId,
    String? userName,
    List<OrderItem>? items,
    double? subtotal,
    double? tax,
    double? total,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? paidAt,
    DateTime? preparedAt,
    DateTime? readyAt,
    DateTime? redeemedAt,
    DateTime? completedAt,
    String? billId,
    String? qrCode,
    String? paymentId,
    String? redeemedByStaffId,
  }) {
    return Order(
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
      preparedAt: preparedAt ?? this.preparedAt,
      readyAt: readyAt ?? this.readyAt,
      redeemedAt: redeemedAt ?? this.redeemedAt,
      completedAt: completedAt ?? this.completedAt,
      billId: billId ?? this.billId,
      qrCode: qrCode ?? this.qrCode,
      paymentId: paymentId ?? this.paymentId,
      redeemedByStaffId: redeemedByStaffId ?? this.redeemedByStaffId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'userId': userId,
      'userName': userName,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'status': status.toString(),
      'createdAt': createdAt.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
      'preparedAt': preparedAt?.toIso8601String(),
      'readyAt': readyAt?.toIso8601String(),
      'redeemedAt': redeemedAt?.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'billId': billId,
      'qrCode': qrCode,
      'paymentId': paymentId,
      'redeemedByStaffId': redeemedByStaffId,
    };
  }
}

/// Order Item - Individual item in an order
class OrderItem {
  final String itemId;
  final String name;
  final double price;
  final int quantity;
  final bool isVeg;
  final String? imageUrl;

  OrderItem({
    required this.itemId,
    required this.name,
    required this.price,
    required this.quantity,
    required this.isVeg,
    this.imageUrl,
  });

  double get totalPrice => price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'name': name,
      'price': price,
      'quantity': quantity,
      'isVeg': isVeg,
      'imageUrl': imageUrl,
    };
  }
}

/// Payment Model - Payment transaction details
class Payment {
  final String paymentId;
  final String orderId;
  final double amount;
  final PaymentMethod method;
  final PaymentStatus status;
  final DateTime createdAt;
  final DateTime? completedAt;
  final String? transactionId;
  final String? upiId;
  final Map<String, dynamic>? metadata;

  Payment({
    required this.paymentId,
    required this.orderId,
    required this.amount,
    required this.method,
    this.status = PaymentStatus.pending,
    required this.createdAt,
    this.completedAt,
    this.transactionId,
    this.upiId,
    this.metadata,
  });

  Payment copyWith({
    String? paymentId,
    String? orderId,
    double? amount,
    PaymentMethod? method,
    PaymentStatus? status,
    DateTime? createdAt,
    DateTime? completedAt,
    String? transactionId,
    String? upiId,
    Map<String, dynamic>? metadata,
  }) {
    return Payment(
      paymentId: paymentId ?? this.paymentId,
      orderId: orderId ?? this.orderId,
      amount: amount ?? this.amount,
      method: method ?? this.method,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
      transactionId: transactionId ?? this.transactionId,
      upiId: upiId ?? this.upiId,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentId': paymentId,
      'orderId': orderId,
      'amount': amount,
      'method': method.toString(),
      'status': status.toString(),
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
      'transactionId': transactionId,
      'upiId': upiId,
      'metadata': metadata,
    };
  }
}

/// Bill Model - Physical and digital bill
class Bill {
  final String billId;
  final String orderId;
  final String userId;
  final String userName;
  final List<OrderItem> items;
  final double subtotal;
  final double tax;
  final double total;
  final DateTime generatedAt;
  final String qrCode;
  final bool isRedeemed;
  final DateTime? redeemedAt;
  final String? redeemedByStaffId;
  final String? redeemedByStaffName;

  // New fields for secure QR system
  final String canteenId;
  final PaymentMethod paymentMethod;
  final String signature; // HMAC-SHA256 signature

  Bill({
    required this.billId,
    required this.orderId,
    required this.userId,
    required this.userName,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.generatedAt,
    required this.qrCode,
    this.isRedeemed = false,
    this.redeemedAt,
    this.redeemedByStaffId,
    this.redeemedByStaffName,
    this.canteenId = 'CANTEEN_001',
    this.paymentMethod = PaymentMethod.upi,
    this.signature = '',
  });

  Bill copyWith({
    String? billId,
    String? orderId,
    String? userId,
    String? userName,
    List<OrderItem>? items,
    double? subtotal,
    double? tax,
    double? total,
    DateTime? generatedAt,
    String? qrCode,
    bool? isRedeemed,
    DateTime? redeemedAt,
    String? redeemedByStaffId,
    String? redeemedByStaffName,
    String? canteenId,
    PaymentMethod? paymentMethod,
    String? signature,
  }) {
    return Bill(
      billId: billId ?? this.billId,
      orderId: orderId ?? this.orderId,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      tax: tax ?? this.tax,
      total: total ?? this.total,
      generatedAt: generatedAt ?? this.generatedAt,
      qrCode: qrCode ?? this.qrCode,
      isRedeemed: isRedeemed ?? this.isRedeemed,
      redeemedAt: redeemedAt ?? this.redeemedAt,
      redeemedByStaffId: redeemedByStaffId ?? this.redeemedByStaffId,
      redeemedByStaffName: redeemedByStaffName ?? this.redeemedByStaffName,
      canteenId: canteenId ?? this.canteenId,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      signature: signature ?? this.signature,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'billId': billId,
      'orderId': orderId,
      'userId': userId,
      'userName': userName,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'tax': tax,
      'total': total,
      'generatedAt': generatedAt.toIso8601String(),
      'qrCode': qrCode,
      'isRedeemed': isRedeemed,
      'redeemedAt': redeemedAt?.toIso8601String(),
      'redeemedByStaffId': redeemedByStaffId,
      'redeemedByStaffName': redeemedByStaffName,
      'canteenId': canteenId,
      'paymentMethod': paymentMethod.toString(),
      'signature': signature,
    };
  }
}
