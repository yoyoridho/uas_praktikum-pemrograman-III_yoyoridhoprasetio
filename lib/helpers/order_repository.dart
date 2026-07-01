import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/laundry_order.dart';

class OrderRepository {
  static const String _storageKey = 'laundry_orders';

  static List<LaundryOrder> get _defaultOrders {
    final now = DateTime.now();
    return [
      LaundryOrder(
        id: _buildOrderId(now, 1),
        customerEmail: 'pelanggan@ukri.com',
        customerName: 'Siti Aminah',
        customerPhone: '081234567890',
        serviceCode: 'LY002',
        serviceName: 'Cuci Setrika',
        servicePrice: 10000,
        weightKg: 3.5,
        notes: 'Pisahkan pakaian putih dan berwarna.',
        status: 'Dicuci',
        createdAt: now.subtract(const Duration(hours: 5)),
        pickupDate: now.add(const Duration(days: 2)),
      ),
      LaundryOrder(
        id: _buildOrderId(now, 2),
        customerEmail: 'pelanggan@ukri.com',
        customerName: 'Budi Santoso',
        customerPhone: '082112223333',
        serviceCode: 'LY003',
        serviceName: 'Express Laundry',
        servicePrice: 15000,
        weightKg: 2,
        notes: 'Dibutuhkan untuk besok pagi.',
        status: 'Siap Diambil',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
        pickupDate: now,
      ),
      LaundryOrder(
        id: _buildOrderId(now, 3),
        customerEmail: 'rina@example.com',
        customerName: 'Rina Putri',
        customerPhone: '085677889900',
        serviceCode: 'LY001',
        serviceName: 'Cuci Kering',
        servicePrice: 7000,
        weightKg: 4,
        notes: 'Tanpa pewangi terlalu kuat.',
        status: 'Selesai',
        createdAt: now.subtract(const Duration(days: 3)),
        pickupDate: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  static Future<List<LaundryOrder>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      final defaults = _defaultOrders;
      await saveOrders(defaults);
      return defaults;
    }

    final decoded = jsonDecode(rawData) as List<dynamic>;
    final orders = decoded
        .map((item) => LaundryOrder.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return orders;
  }

  static Future<void> saveOrders(List<LaundryOrder> orders) async {
    final prefs = await SharedPreferences.getInstance();
    final sortedOrders = List<LaundryOrder>.from(orders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final encoded =
        jsonEncode(sortedOrders.map((item) => item.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  static Future<List<LaundryOrder>> getOrdersByCustomer(String email) async {
    final normalizedEmail = email.trim().toLowerCase();
    final orders = await getOrders();
    return orders
        .where((item) => item.customerEmail.toLowerCase() == normalizedEmail)
        .toList();
  }

  static Future<String> generateOrderId() async {
    final orders = await getOrders();
    final now = DateTime.now();
    var nextNumber = orders.length + 1;
    var id = _buildOrderId(now, nextNumber);

    while (orders.any((item) => item.id == id)) {
      nextNumber++;
      id = _buildOrderId(now, nextNumber);
    }

    return id;
  }

  static Future<void> addOrder(LaundryOrder order) async {
    final orders = await getOrders();
    orders.add(order);
    await saveOrders(orders);
  }

  static Future<void> updateOrder(String id, LaundryOrder updatedOrder) async {
    final orders = await getOrders();
    final index = orders.indexWhere((item) => item.id == id);

    if (index != -1) {
      orders[index] = updatedOrder;
      await saveOrders(orders);
    }
  }

  static Future<void> deleteOrder(String id) async {
    final orders = await getOrders();
    orders.removeWhere((item) => item.id == id);
    await saveOrders(orders);
  }

  static Future<LaundryOrder?> findById(String id) async {
    final orders = await getOrders();
    try {
      return orders.firstWhere((item) => item.id == id);
    } catch (_) {
      return null;
    }
  }

  static String _buildOrderId(DateTime date, int number) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final sequence = number.toString().padLeft(3, '0');
    return 'TRX-$year$month$day-$sequence';
  }
}
