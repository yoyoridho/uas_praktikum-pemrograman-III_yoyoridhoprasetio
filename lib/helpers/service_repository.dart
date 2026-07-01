import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/laundry_service.dart';

class ServiceRepository {
  static const String _storageKey = 'laundry_services';

  static List<LaundryService> get _defaultServices => const [
        LaundryService(
          code: 'LY001',
          name: 'Cuci Kering',
          price: 7000,
          description: 'Layanan cuci pakaian sampai kering dan siap dilipat.',
          duration: '2 hari',
        ),
        LaundryService(
          code: 'LY002',
          name: 'Cuci Setrika',
          price: 10000,
          description: 'Paket cuci, pengeringan, dan setrika rapi.',
          duration: '2 hari',
        ),
        LaundryService(
          code: 'LY003',
          name: 'Express Laundry',
          price: 15000,
          description: 'Layanan cepat untuk kebutuhan mendesak pelanggan.',
          duration: '1 hari',
        ),
        LaundryService(
          code: 'LY004',
          name: 'Setrika Saja',
          price: 5000,
          description: 'Layanan setrika pakaian agar rapi dan wangi.',
          duration: '1 hari',
        ),
      ];

  static Future<List<LaundryService>> getServices() async {
    final prefs = await SharedPreferences.getInstance();
    final rawData = prefs.getString(_storageKey);

    if (rawData == null || rawData.isEmpty) {
      await saveServices(_defaultServices);
      return List<LaundryService>.from(_defaultServices);
    }

    final decoded = jsonDecode(rawData) as List<dynamic>;
    return decoded
        .map((item) => LaundryService.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  static Future<void> saveServices(List<LaundryService> services) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(services.map((item) => item.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }

  static Future<void> addService(LaundryService service) async {
    final services = await getServices();
    services.add(service);
    await saveServices(services);
  }

  static Future<void> updateService(
      String oldCode, LaundryService updatedService) async {
    final services = await getServices();
    final index = services.indexWhere((item) => item.code == oldCode);

    if (index != -1) {
      services[index] = updatedService;
      await saveServices(services);
    }
  }

  static Future<void> deleteService(String code) async {
    final services = await getServices();
    services.removeWhere((item) => item.code == code);
    await saveServices(services);
  }

  static Future<LaundryService?> findByCode(String code) async {
    final services = await getServices();
    try {
      return services.firstWhere((item) => item.code == code);
    } catch (_) {
      return null;
    }
  }

  static Future<bool> isCodeExists(String code, {String? ignoredCode}) async {
    final services = await getServices();
    return services.any(
      (item) =>
          item.code.toLowerCase() == code.toLowerCase() &&
          item.code != ignoredCode,
    );
  }
}
