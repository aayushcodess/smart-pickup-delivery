import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import 'splash_login.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    Widget tile(IconData i, String t, {VoidCallback? onTap, Color? color}) => ListTile(
          leading: Icon(i, color: color ?? AppColors.primary),
          title: Text(t, style: TextStyle(color: color)),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap ?? () {},
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: cardDecoration(),
          child: Column(children: [
            const CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFE0E7FF),
                child: Icon(Icons.person, size: 40, color: AppColors.primary)),
            const SizedBox(height: 12),
            Text(s.userName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            Text(s.email, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 18),
            Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _num('${s.total}', 'Orders'),
              _num('${s.delivered}', 'Delivered'),
              _num('₹${s.spent.toStringAsFixed(0)}', 'Spent'),
            ]),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: cardDecoration(),
          child: Column(children: [
            tile(Icons.location_on_outlined, 'Saved Addresses'),
            tile(Icons.payment_outlined, 'Payment Methods'),
            tile(Icons.notifications_outlined, 'Notifications'),
            tile(Icons.help_outline, 'Help & Support'),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: cardDecoration(),
          child: tile(Icons.logout, 'Logout',
              color: Colors.red,
              onTap: () => Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (r) => false)),
        ),
      ]),
    );
  }

  Widget _num(String v, String l) => Column(children: [
        Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary)),
        Text(l, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ]);
}
