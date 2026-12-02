import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _filter = 'All';
  static const _filters = ['All', 'Active', 'Delivered', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final list = s.orders.where((o) {
      switch (_filter) {
        case 'Active':
          return o.status.isActive;
        case 'Delivered':
          return o.status == OrderStatus.delivered;
        case 'Cancelled':
          return o.status == OrderStatus.cancelled;
        default:
          return true;
      }
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: Column(children: [
        SizedBox(
          height: 48,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: _filters
                .map((f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ))
                .toList(),
          ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No orders found'))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: list.map((o) => OrderCard(order: o)).toList()),
        ),
      ]),
    );
  }
}

class StatusChip extends StatelessWidget {
  final OrderStatus status;
  const StatusChip(this.status, {super.key});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: status.color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(status.icon, size: 14, color: status.color),
        const SizedBox(width: 4),
        Text(status.label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: status.color)),
      ]),
    );
  }
}

class OrderCard extends StatelessWidget {
  final Order order;
  const OrderCard({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: order.id))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: cardDecoration(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('#${order.id}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dark)),
            const SizedBox(width: 8),
            Text(order.type, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            const Spacer(),
            StatusChip(order.status),
          ]),
          const SizedBox(height: 14),
          _AddressRow(Icons.radio_button_checked, AppColors.primary, order.pickupAddress),
          Container(
              margin: const EdgeInsets.only(left: 9),
              height: 14,
              width: 2,
              color: Colors.grey.shade300),
          _AddressRow(Icons.location_on, const Color(0xFFEF4444), order.dropAddress),
          const Divider(height: 24),
          Row(children: [
            const Icon(Icons.access_time, size: 16, color: AppColors.muted),
            const SizedBox(width: 6),
            Text(fmtDate(order.slot),
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            const Spacer(),
            Text('₹${order.fee.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.dark)),
          ]),
        ]),
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _AddressRow(this.icon, this.color, this.text);
  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ]);
}

class OrderDetailScreen extends StatelessWidget {
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final o = store.byId(orderId);
    final stepIndex = trackingFlow.indexOf(o.status);
    final cancelled = o.status == OrderStatus.cancelled;

    return Scaffold(
      appBar: AppBar(title: Text('Order #${o.id}')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        // Map placeholder
        Container(
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: const LinearGradient(
                colors: [Color(0xFFE0E7FF), Color(0xFFCFFAFE)]),
          ),
          child: Stack(children: [
            Positioned.fill(child: CustomPaint(painter: _RoutePainter())),
            const Positioned(left: 36, bottom: 30, child: Icon(Icons.radio_button_checked, color: AppColors.primary)),
            const Positioned(right: 36, top: 26, child: Icon(Icons.location_on, color: Color(0xFFEF4444), size: 30)),
            Positioned(
                left: 14, top: 12, child: StatusChip(o.status)),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: cardDecoration(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Tracking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            if (cancelled)
              const Text('This order was cancelled.', style: TextStyle(color: Colors.red))
            else
              ...List.generate(trackingFlow.length, (i) {
                final done = i <= stepIndex;
                final st = trackingFlow[i];
                return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Column(children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: done ? st.color : Colors.grey.shade300,
                      child: Icon(done ? Icons.check : st.icon, size: 14, color: Colors.white),
                    ),
                    if (i != trackingFlow.length - 1)
                      Container(width: 2, height: 28, color: i < stepIndex ? st.color : Colors.grey.shade300),
                  ]),
                  const SizedBox(width: 12),
                  Padding(
                    padding: const EdgeInsets.only(top: 3),
                    child: Text(st.label,
                        style: TextStyle(
                            fontWeight: i == stepIndex ? FontWeight.w700 : FontWeight.w500,
                            color: done ? AppColors.dark : AppColors.muted)),
                  ),
                ]);
              }),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: cardDecoration(),
          child: Column(children: [
            _info('Package', '${o.item} (${o.size})'),
            _info('Pickup', o.pickupAddress),
            _info('Drop', o.dropAddress),
            _info('Contact', '${o.contactName} • ${o.phone}'),
            _info('Slot', fmtDate(o.slot)),
            if (o.notes.isNotEmpty) _info('Notes', o.notes),
            _info('Fee', '₹${o.fee.toStringAsFixed(0)}'),
          ]),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: cardDecoration(),
          child: Row(children: [
            const CircleAvatar(
                radius: 24,
                backgroundColor: Color(0xFFE0E7FF),
                child: Icon(Icons.person, color: AppColors.primary)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(o.driver.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(o.driver.vehicle, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                Row(children: [
                  const Icon(Icons.star, size: 14, color: Colors.amber),
                  Text(' ${o.driver.rating}', style: const TextStyle(fontSize: 12)),
                ]),
              ]),
            ),
            IconButton.filledTonal(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling ${o.driver.phone}…'))),
              icon: const Icon(Icons.call),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        if (o.status.isActive) ...[
          FilledButton.icon(
            onPressed: () => store.advance(o.id),
            icon: const Icon(Icons.skip_next),
            label: const Text('Simulate Next Status'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: Colors.red,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Cancel order?'),
                  content: const Text('This action cannot be undone.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('No')),
                    TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Yes, cancel')),
                  ],
                ),
              );
              if (ok == true) store.cancel(o.id);
            },
            child: const Text('Cancel Order'),
          ),
        ],
      ]),
    );
  }

  Widget _info(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: 80, child: Text(k, style: const TextStyle(color: AppColors.muted))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      );
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(48, size.height - 38)
      ..cubicTo(size.width * 0.3, size.height * 0.2, size.width * 0.6,
          size.height * 0.9, size.width - 48, 40);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
