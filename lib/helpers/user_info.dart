import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class UserInfoHelper {
  static const String roleManager = 'pengelola';
  static const String roleCustomer = 'pelanggan';

  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyName = 'user_name';
  static const String _keyEmail = 'user_email';
  static const String _keyPassword = 'user_password';
  static const String _keyPhone = 'user_phone';
  static const String _keyRole = 'user_role';
  static const String _keyUsers = 'registered_users';

  static const String demoEmail = demoManagerEmail;
  static const String demoManagerEmail = 'admin@ukri.com';
  static const String demoCustomerEmail = 'pelanggan@ukri.com';
  static const String demoPassword = '12345678';
  static const String demoName = 'Admin Ukri';
  static const String demoCustomerName = 'Siti Aminah';
  static const String demoCustomerPhone = '081234567890';

  static List<Map<String, String>> get _defaultUsers => const [
        {
          'name': demoName,
          'email': demoManagerEmail,
          'password': demoPassword,
          'phone': '081100000001',
          'role': roleManager,
        },
        {
          'name': demoCustomerName,
          'email': demoCustomerEmail,
          'password': demoPassword,
          'phone': demoCustomerPhone,
          'role': roleCustomer,
        },
      ];

  static Future<void> register({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsers(prefs);
    final normalizedEmail = _normalizeEmail(email);

    users.removeWhere(
      (item) =>
          _normalizeEmail(item['email']?.toString() ?? '') == normalizedEmail,
    );
    users.add({
      'name': name,
      'email': normalizedEmail,
      'password': password,
      'phone': phone,
      'role': _normalizeRole(role),
    });

    await _saveUsers(prefs, users);
  }

  static Future<bool> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsers(prefs);
    final normalizedEmail = _normalizeEmail(email);

    Map<String, dynamic>? matchedUser;
    for (final user in users) {
      final savedEmail = _normalizeEmail(user['email']?.toString() ?? '');
      final savedPassword = user['password']?.toString() ?? '';
      if (savedEmail == normalizedEmail && savedPassword == password) {
        matchedUser = user;
        break;
      }
    }

    if (matchedUser == null) return false;

    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(
        _keyName, matchedUser['name']?.toString() ?? demoName);
    await prefs.setString(_keyEmail, normalizedEmail);
    await prefs.setString(_keyPhone, matchedUser['phone']?.toString() ?? '');
    await prefs.setString(
      _keyRole,
      _normalizeRole(matchedUser['role']?.toString() ?? roleCustomer),
    );

    return true;
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  static Future<String> getCurrentName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName) ?? demoName;
  }

  static Future<String> getCurrentEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail) ?? demoManagerEmail;
  }

  static Future<String> getCurrentPhone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyPhone) ?? '';
  }

  static Future<String> getCurrentRole() async {
    final prefs = await SharedPreferences.getInstance();
    return _normalizeRole(prefs.getString(_keyRole) ?? roleManager);
  }

  static Future<bool> isManager() async {
    return await getCurrentRole() == roleManager;
  }

  static Future<bool> isEmailExists(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _getUsers(prefs);
    final normalizedEmail = _normalizeEmail(email);
    return users.any(
      (item) =>
          _normalizeEmail(item['email']?.toString() ?? '') == normalizedEmail,
    );
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, false);
  }

  static Future<List<Map<String, dynamic>>> _getUsers(
    SharedPreferences prefs,
  ) async {
    final rawData = prefs.getString(_keyUsers);
    final users = <Map<String, dynamic>>[];

    if (rawData != null && rawData.isNotEmpty) {
      final decoded = jsonDecode(rawData) as List<dynamic>;
      users.addAll(decoded.map((item) => Map<String, dynamic>.from(item)));
    }

    for (final defaultUser in _defaultUsers) {
      final exists = users.any(
        (item) =>
            _normalizeEmail(item['email']?.toString() ?? '') ==
            defaultUser['email'],
      );
      if (!exists) {
        users.add(Map<String, dynamic>.from(defaultUser));
      }
    }

    final legacyEmail = prefs.getString(_keyEmail);
    final legacyPassword = prefs.getString(_keyPassword);
    final legacyName = prefs.getString(_keyName);
    if (legacyEmail != null &&
        legacyPassword != null &&
        legacyEmail.trim().isNotEmpty) {
      final normalizedLegacyEmail = _normalizeEmail(legacyEmail);
      final exists = users.any(
        (item) =>
            _normalizeEmail(item['email']?.toString() ?? '') ==
            normalizedLegacyEmail,
      );
      if (!exists) {
        users.add({
          'name': legacyName ?? normalizedLegacyEmail,
          'email': normalizedLegacyEmail,
          'password': legacyPassword,
          'phone': prefs.getString(_keyPhone) ?? '',
          'role': prefs.getString(_keyRole) ?? roleCustomer,
        });
      }
    }

    await _saveUsers(prefs, users);
    return users;
  }

  static Future<void> _saveUsers(
    SharedPreferences prefs,
    List<Map<String, dynamic>> users,
  ) async {
    await prefs.setString(_keyUsers, jsonEncode(users));
  }

  static String _normalizeEmail(String value) {
    return value.trim().toLowerCase();
  }

  static String _normalizeRole(String value) {
    return value == roleManager ? roleManager : roleCustomer;
  }
}
