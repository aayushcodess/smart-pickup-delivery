import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';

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
