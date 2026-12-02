import 'package:flutter/material.dart';

enum OrderStatus { scheduled, pickedUp, inTransit, outForDelivery, delivered, cancelled }

extension OrderStatusX on OrderStatus {
  String get label => const {
        OrderStatus.scheduled: 'Scheduled',
        OrderStatus.pickedUp: 'Picked Up',
        OrderStatus.inTransit: 'In Transit',
        OrderStatus.outForDelivery: 'Out for Delivery',
        OrderStatus.delivered: 'Delivered',
        OrderStatus.cancelled: 'Cancelled',
      }[this]!;

  Color get color => const {
        OrderStatus.scheduled: Color(0xFFF59E0B),
        OrderStatus.pickedUp: Color(0xFF3B82F6),
        OrderStatus.inTransit: Color(0xFF6366F1),
        OrderStatus.outForDelivery: Color(0xFF06B6D4),
        OrderStatus.delivered: Color(0xFF10B981),
        OrderStatus.cancelled: Color(0xFFEF4444),
      }[this]!;

  IconData get icon => const {
        OrderStatus.scheduled: Icons.schedule,
        OrderStatus.pickedUp: Icons.inventory_2_outlined,
        OrderStatus.inTransit: Icons.local_shipping_outlined,
        OrderStatus.outForDelivery: Icons.directions_bike_outlined,
        OrderStatus.delivered: Icons.check_circle_outline,
        OrderStatus.cancelled: Icons.cancel_outlined,
      }[this]!;

  bool get isActive => this != OrderStatus.delivered && this != OrderStatus.cancelled;
}

const trackingFlow = [
  OrderStatus.scheduled,
  OrderStatus.pickedUp,
  OrderStatus.inTransit,
  OrderStatus.outForDelivery,
  OrderStatus.delivered,
];

class Driver {
  final String name;
  final String vehicle;
  final String phone;
  final double rating;
  const Driver(this.name, this.vehicle, this.phone, this.rating);
}

class Order {
  final String id;
  final String type; // Pickup or Delivery
  final String item;
  final String size;
  final String pickupAddress;
  final String dropAddress;
  final String contactName;
  final String phone;
  final DateTime slot;
  final String notes;
  final double fee;
  final Driver driver;
  OrderStatus status;

  Order({
    required this.id,
    required this.type,
    required this.item,
    required this.size,
    required this.pickupAddress,
    required this.dropAddress,
    required this.contactName,
    required this.phone,
    required this.slot,
    required this.notes,
    required this.fee,
    required this.driver,
    this.status = OrderStatus.scheduled,
  });
}

String fmtDate(DateTime d) {
  const m = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final mm = d.minute.toString().padLeft(2, '0');
  final ap = d.hour >= 12 ? 'PM' : 'AM';
  return '${d.day} ${m[d.month - 1]}, $h:$mm $ap';
}

const drivers = [
  Driver('Rahul Sharma', 'Bike • MH 04 AB 1234', '+91 98200 11111', 4.8),
  Driver('Anita Patil', 'Van • MH 02 CD 5678', '+91 98200 22222', 4.9),
  Driver('Imran Shaikh', 'Bike • MH 05 EF 9012', '+91 98200 33333', 4.6),
];

class AppStore extends ChangeNotifier {
  String userName = 'Aayush Vengurlekar';
  String email = 'aayush@example.com';
  int _counter = 1005;

  final List<Order> orders = [
    Order(
        id: 'SPD1001', type: 'Delivery', item: 'Documents', size: 'Small',
        pickupAddress: 'Hiranandani Estate, Thane West',
        dropAddress: 'BKC, Mumbai', contactName: 'Neha Kapoor',
        phone: '+91 99200 12345', slot: DateTime.now().add(const Duration(hours: 2)),
        notes: 'Handle with care', fee: 60, driver: drivers[0],
        status: OrderStatus.inTransit),
    Order(
        id: 'SPD1002', type: 'Pickup', item: 'Electronics', size: 'Medium',
        pickupAddress: 'Viviana Mall, Thane',
        dropAddress: 'Powai, Mumbai', contactName: 'Rohan Desai',
        phone: '+91 99200 54321', slot: DateTime.now().add(const Duration(hours: 5)),
        notes: 'Call before arriving', fee: 120, driver: drivers[1],
        status: OrderStatus.scheduled),
    Order(
        id: 'SPD1003', type: 'Delivery', item: 'Groceries', size: 'Large',
        pickupAddress: 'D-Mart, Kolshet Road',
        dropAddress: 'Ghodbunder Road, Thane', contactName: 'Priya Nair',
        phone: '+91 99200 67890', slot: DateTime.now().subtract(const Duration(hours: 3)),
        notes: '', fee: 180, driver: drivers[2],
        status: OrderStatus.outForDelivery),
    Order(
        id: 'SPD1004', type: 'Delivery', item: 'Clothing', size: 'Medium',
        pickupAddress: 'Lodha Paradise, Thane',
        dropAddress: 'Andheri East, Mumbai', contactName: 'Karan Joshi',
        phone: '+91 99200 98765', slot: DateTime.now().subtract(const Duration(days: 1)),
        notes: 'Leave with security', fee: 110, driver: drivers[0],
        status: OrderStatus.delivered),
  ];

  int get total => orders.length;
  int get active => orders.where((o) => o.status.isActive).length;
  int get delivered => orders.where((o) => o.status == OrderStatus.delivered).length;
  double get spent => orders
      .where((o) => o.status != OrderStatus.cancelled)
      .fold(0.0, (s, o) => s + o.fee);

  Order byId(String id) => orders.firstWhere((o) => o.id == id);

  void addOrder({
    required String type, required String item, required String size,
    required String pickup, required String drop, required String contact,
    required String phone, required DateTime slot, required String notes,
  }) {
    final fee = {'Small': 60.0, 'Medium': 120.0, 'Large': 180.0}[size]!;
    orders.insert(
        0,
        Order(
            id: 'SPD${_counter++}', type: type, item: item, size: size,
            pickupAddress: pickup, dropAddress: drop, contactName: contact,
            phone: phone, slot: slot, notes: notes, fee: fee,
            driver: drivers[_counter % drivers.length]));
    notifyListeners();
  }

  void advance(String id) {
    final o = byId(id);
    final i = trackingFlow.indexOf(o.status);
    if (i >= 0 && i < trackingFlow.length - 1) {
      o.status = trackingFlow[i + 1];
      notifyListeners();
    }
  }

  void cancel(String id) {
    byId(id).status = OrderStatus.cancelled;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppStore> {
  const AppScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
