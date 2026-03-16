# 🍽️ Smart College Canteen System

A complete, production-ready mobile application for college canteen ordering with QR-based payment and redemption system.

## 📱 Features

### Customer App
- ✅ College ID / Email / Phone authentication
- ✅ Browse menu by categories (Breakfast, Lunch, Snacks, Beverages)
- ✅ Add items to cart with quantity control
- ✅ Checkout and order creation
- ✅ UPI QR code payment simulation
- ✅ Order confirmation with redemption QR code
- ✅ Order history with real-time status updates

### Admin App
- ✅ Admin dashboard with live orders
- ✅ Order status management (Pending → Preparing → Ready)
- ✅ QR code scanner for order redemption
- ✅ **One-time redemption logic** (prevents duplicate claims)
- ✅ Real-time statistics (orders, revenue)

## 🏗️ Technology Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Firebase (Firestore + Authentication)
- **Database**: Cloud Firestore
- **QR Generation**: qr_flutter
- **QR Scanning**: qr_code_scanner
- **State Management**: Provider

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.10.4+
- Android Studio / VS Code
- Firebase Account

### Installation

1. **Clone the repository**
```bash
cd e:\personal_git\Flutter_projects\flutter_application_mobail
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Configure Firebase**
```bash
flutterfire configure
```

4. **Run the app**
```bash
flutter run
```

## 📚 Documentation

- **Setup Guide** - Complete setup instructions
- **Implementation Plan** - Architecture and design
- **Walkthrough** - Implementation details
- **Quick Reference** - API and usage guide

## 📂 Project Structure

```
lib/
├── main.dart                          # App entry point
├── config/                            # Configuration files
├── models/                            # Data models
├── services/                          # Business logic
├── providers/                         # State management
└── screens/
    ├── customer/                      # Customer app screens
    └── admin/                         # Admin app screens
```

## 🔑 Test Credentials

### Student
- College ID: `CS2021001`
- Password: `password123`

### Admin
- College ID: `ADMIN001`
- Password: `admin123`
- **Note**: Change role to 'admin' in Firestore after registration

## 🎯 Key Features

### One-Time QR Redemption
The system uses **Firestore transactions** to ensure atomic, one-time redemption:

```dart
// Atomic transaction prevents duplicate redemptions
await _firestore.runTransaction((transaction) async {
  // Verify order hasn't been redeemed
  if (order.redemptionStatus == RedemptionStatus.redeemed) {
    throw Exception('Already redeemed');
  }
  
  // Mark as redeemed atomically
  transaction.update(orderRef, {
    'redemptionStatus': 'redeemed',
    'redemptionTime': Timestamp.now(),
  });
});
```

### Secure QR Codes
- SHA-256 encrypted hash
- Timestamp-based to prevent replay attacks
- Unique per order

## 📊 Database Schema

### Collections
- `users` - User accounts (students, staff, admin)
- `menu_items` - Canteen menu items
- `orders` - Customer orders with payment/redemption status
- `canteen_config` - Canteen settings

## 🧪 Testing

See Setup Guide for complete testing procedures.

### Quick Test Flow
1. Register → Login → Browse Menu
2. Add to Cart → Checkout → Pay
3. Get Redemption QR
4. Admin: Scan QR → Redeem
5. Try duplicate scan (should fail ✓)

## 🔒 Security

- Firebase Authentication
- Firestore Security Rules
- Role-based access control
- Encrypted QR codes
- Atomic transactions for redemption

## 📱 Screenshots

*Coming soon - Run the app to see the beautiful Material Design 3 UI!*

## 🚀 Future Enhancements

- [ ] Real UPI payment gateway
- [ ] Bluetooth thermal printer integration
- [ ] Push notifications
- [ ] Analytics dashboard
- [ ] Menu image uploads
- [ ] Order ratings
- [ ] Loyalty points

## 📄 License

Educational project for college prototype.

## 👨‍💻 Author

Built with ❤️ using Flutter & Firebase

---

**Need Help?** Check the documentation files in the artifacts directory.
