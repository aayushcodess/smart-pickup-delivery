import 'package:flutter/material.dart';
import 'app_state.dart';
import 'theme.dart';
import 'screens/splash_login.dart';

void main() {
  runApp(AppScope(store: AppStore(), child: const SmartApp()));
}

class SmartApp extends StatelessWidget {
  const SmartApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Pickup & Delivery',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const SplashScreen(),
    );
  }
}
