import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'config/theme_config.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/menu_provider.dart';
import 'services/admin_logger.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => AdminLogger()),
        ChangeNotifierProxyProvider2<MenuProvider, AdminLogger, OrderProvider>(
          create: (_) => OrderProvider(),
          update: (_, menuProvider, adminLogger, orderProvider) =>
              orderProvider!..updateProviders(
                menuProvider: menuProvider,
                adminLogger: adminLogger,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'Smart Canteen',
        debugShowCheckedModeBanner: false,
        theme: LuxuryTheme.theme,
        home: const SplashScreen(),
      ),
    );
  }
}
