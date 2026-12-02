import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import 'orders_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onNew;
  final VoidCallback onSeeAll;
  const DashboardScreen({super.key, required this.onNew, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final activeOrders = s.orders.where((o) => o.status.isActive).take(3).toList();

    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 28),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [AppColors.dark, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          ),
          child: SafeArea(
            bottom: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 14),
              Row(children: [
                const CircleAvatar(
                    backgroundColor: Colors.white24,
                    child: Icon(Icons.person, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Good day,', style: TextStyle(color: Colors.white70, fontSize: 13)),
                    Text(s.userName,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  ]),
                ),
                IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.notifications_none, color: Colors.white)),
              ]),
              const SizedBox(height: 24),
              const Text('Schedule a pickup\nin under a minute',
                  style: TextStyle(
                      color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, height: 1.25)),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onNew,
                style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primary,
                    minimumSize: const Size(190, 48)),
                icon: const Icon(Icons.add),
                label: const Text('New Request'),
              ),
            ]),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.55,
              children: [
                _Stat('Total Orders', '${s.total}', Icons.inventory_2_outlined, AppColors.primary),
                _Stat('Active', '${s.active}', Icons.local_shipping_outlined, const Color(0xFFF59E0B)),
                _Stat('Delivered', '${s.delivered}', Icons.check_circle_outline, const Color(0xFF10B981)),
                _Stat('Spent', '₹${s.spent.toStringAsFixed(0)}', Icons.account_balance_wallet_outlined, AppColors.accent),
              ],
            ),
            const SizedBox(height: 24),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Active Deliveries',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.dark)),
              TextButton(onPressed: onSeeAll, child: const Text('See all')),
            ]),
            if (activeOrders.isEmpty)
              const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No active deliveries')))
            else
              ...activeOrders.map((o) => OrderCard(order: o)),
          ]),
        ),
      ]),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  const _Stat(this.label, this.value, this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 20),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.dark)),
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
      ]),
    );
  }
}
