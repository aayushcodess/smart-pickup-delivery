import 'package:flutter/material.dart';

// ===== theme.dart =====

class AppColors {
  static const primary = Color(0xFF4F46E5);
  static const accent = Color(0xFF06B6D4);
  static const bg = Color(0xFFF5F6FA);
  static const dark = Color(0xFF1E1B4B);
  static const muted = Color(0xFF6B7280);
}

ThemeData buildTheme() {
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    scaffoldBackgroundColor: AppColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: AppColors.dark,
      titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.dark),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade200)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

BoxDecoration cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 5))
      ],
    );

// ===== app_state.dart =====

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

// ===== screens/splash_login.dart =====

const _gradient = LinearGradient(
    colors: [AppColors.dark, AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight);

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const LoginScreen()));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: _gradient),
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15), shape: BoxShape.circle),
              child: const Icon(Icons.local_shipping_rounded,
                  size: 64, color: Colors.white),
            ),
            const SizedBox(height: 24),
            const Text('Smart Pickup & Delivery',
                style: TextStyle(
                    color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Fast. Trackable. Reliable.',
                style: TextStyle(color: Colors.white.withOpacity(0.7))),
            const SizedBox(height: 36),
            const CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          ]),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'aarav@example.com');
  final _pass = TextEditingController(text: '123456');
  bool _hide = true;
  bool _loading = false;

  Future<void> _login() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const HomeShell()));
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(children: [
        Container(
          height: 280,
          width: double.infinity,
          decoration: const BoxDecoration(
              gradient: _gradient,
              borderRadius:
                  BorderRadius.vertical(bottom: Radius.circular(40))),
          child: const SafeArea(
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.local_shipping_rounded, size: 60, color: Colors.white),
              SizedBox(height: 14),
              Text('Welcome Back',
                  style: TextStyle(
                      color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
              SizedBox(height: 6),
              Text('Sign in to manage your pickups',
                  style: TextStyle(color: Colors.white70)),
            ]),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _form,
              child: Column(children: [
                const SizedBox(height: 12),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _pass,
                  obscureText: _hide,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                        icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _hide = !_hide)),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? 'Min 6 characters' : null,
                ),
                Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                        onPressed: () {}, child: const Text('Forgot password?'))),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: _loading ? null : _login,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Sign In'),
                ),
                const SizedBox(height: 18),
                const Text('Demo login — any valid email & 6+ char password',
                    style: TextStyle(color: AppColors.muted, fontSize: 12)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}

// ===== screens/home_shell.dart =====

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _go(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(onNew: () => _go(2), onSeeAll: () => _go(1)),
      const OrdersScreen(),
      CreateOrderScreen(onCreated: () => _go(1)),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        backgroundColor: Colors.white,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.add_box_outlined), selectedIcon: Icon(Icons.add_box), label: 'New'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// ===== screens/dashboard_screen.dart =====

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

// ===== screens/orders_screen.dart =====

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

// ===== screens/create_order_screen.dart =====

class CreateOrderScreen extends StatefulWidget {
  final VoidCallback onCreated;
  const CreateOrderScreen({super.key, required this.onCreated});
  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _form = GlobalKey<FormState>();
  final _pickup = TextEditingController();
  final _drop = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();

  String _type = 'Pickup';
  String _item = 'Documents';
  String _size = 'Small';
  DateTime _slot = DateTime.now().add(const Duration(hours: 2));

  static const _items = ['Documents', 'Electronics', 'Groceries', 'Clothing', 'Food', 'Other'];
  static const _fees = {'Small': 60, 'Medium': 120, 'Large': 180};

  @override
  void dispose() {
    for (final c in [_pickup, _drop, _name, _phone, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickSlot() async {
    final d = await showDatePicker(
        context: context,
        initialDate: _slot,
        firstDate: DateTime.now(),
        lastDate: DateTime.now().add(const Duration(days: 60)));
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_slot));
    if (t == null) return;
    setState(() => _slot = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    AppScope.of(context).addOrder(
      type: _type, item: _item, size: _size,
      pickup: _pickup.text.trim(), drop: _drop.text.trim(),
      contact: _name.text.trim(), phone: _phone.text.trim(),
      slot: _slot, notes: _notes.text.trim(),
    );
    _form.currentState!.reset();
    for (final c in [_pickup, _drop, _name, _phone, _notes]) {
      c.clear();
    }
    ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request created successfully ✅')));
    widget.onCreated();
  }

  String? _req(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;

  Widget _label(String t) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 8),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.dark)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Request')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 30), children: [
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Pickup', icon: Icon(Icons.inventory_2_outlined), label: Text('Pickup')),
                ButtonSegment(value: 'Delivery', icon: Icon(Icons.local_shipping_outlined), label: Text('Delivery')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
          ),
          _label('Addresses'),
          TextFormField(
              controller: _pickup, validator: _req,
              decoration: const InputDecoration(labelText: 'Pickup address', prefixIcon: Icon(Icons.radio_button_checked))),
          const SizedBox(height: 12),
          TextFormField(
              controller: _drop, validator: _req,
              decoration: const InputDecoration(labelText: 'Drop address', prefixIcon: Icon(Icons.location_on_outlined))),
          _label('Contact person'),
          TextFormField(
              controller: _name, validator: _req,
              decoration: const InputDecoration(labelText: 'Full name', prefixIcon: Icon(Icons.person_outline))),
          const SizedBox(height: 12),
          TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              validator: (v) => (v == null || v.trim().length < 10) ? 'Enter valid phone number' : null,
              decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_outlined))),
          _label('Package'),
          DropdownButtonFormField<String>(
            value: _item,
            decoration: const InputDecoration(prefixIcon: Icon(Icons.category_outlined)),
            items: _items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (v) => setState(() => _item = v!),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: _fees.keys
                .map((k) => ChoiceChip(
                      label: Text('$k • ₹${_fees[k]}'),
                      selected: _size == k,
                      onSelected: (_) => setState(() => _size = k),
                    ))
                .toList(),
          ),
          _label('Pickup slot'),
          InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: _pickSlot,
            child: InputDecorator(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.event_outlined)),
              child: Text(fmtDate(_slot)),
            ),
          ),
          _label('Notes (optional)'),
          TextFormField(
              controller: _notes, maxLines: 3,
              decoration: const InputDecoration(hintText: 'Any special instructions…')),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: cardDecoration(),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Estimated fee', style: TextStyle(color: AppColors.muted)),
              Text('₹${_fees[_size]}',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
            ]),
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: _submit, child: const Text('Schedule Request')),
        ]),
      ),
    );
  }
}

// ===== screens/profile_screen.dart =====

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

// ===== main.dart =====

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