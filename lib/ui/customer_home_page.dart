import 'package:flutter/material.dart';

import '../helpers/order_repository.dart';
import '../helpers/user_info.dart';
import '../model/laundry_order.dart';
import '../widget/warning_dialog.dart';
import 'login_page.dart';
import 'order_form.dart';
import 'order_page.dart';
import 'service_catalog_page.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  String _name = '';
  String _email = '';
  String _phone = '';
  List<LaundryOrder> _orders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCustomerData();
  }

  Future<void> _loadCustomerData() async {
    final name = await UserInfoHelper.getCurrentName();
    final email = await UserInfoHelper.getCurrentEmail();
    final phone = await UserInfoHelper.getCurrentPhone();
    final orders = await OrderRepository.getOrdersByCustomer(email);

    if (!mounted) return;
    setState(() {
      _name = name;
      _email = email;
      _phone = phone;
      _orders = orders;
      _isLoading = false;
    });
  }

  Future<void> _logout() async {
    final confirm = await showWarningDialog(
      context,
      title: 'Konfirmasi Logout',
      message: 'Apakah Anda yakin ingin keluar dari aplikasi?',
    );

    if (!confirm) return;

    await UserInfoHelper.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  int get _activeOrderCount => _orders.where((item) => item.isActive).length;

  int get _readyOrderCount =>
      _orders.where((item) => item.status == 'Siap Diambil').length;

  int get _completedTotal {
    return _orders
        .where((item) => item.status == 'Selesai')
        .fold<int>(0, (total, item) => total + item.totalPrice);
  }

  List<LaundryOrder> get _latestOrders => _orders.take(3).toList();

  Future<void> _createOrder() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OrderFormPage(
          customerMode: true,
          ownerEmail: _email,
          ownerName: _name,
          ownerPhone: _phone,
        ),
      ),
    );

    if (result == true) {
      await _loadCustomerData();
    }
  }

  Future<void> _openOrders() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderPage(
          customerMode: true,
          customerEmail: _email,
        ),
      ),
    );
    await _loadCustomerData();
  }

  Future<void> _openCatalog() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ServiceCatalogPage()),
    );
  }

  String _formatRupiah(int value) {
    final text = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final position = text.length - i;
      buffer.write(text[i]);
      if (position > 1 && position % 3 == 1) {
        buffer.write('.');
      }
    }
    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Beranda Pelanggan'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                decoration: const BoxDecoration(color: Color(0xFF3563E9)),
                currentAccountPicture: const CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: Color(0xFF3563E9)),
                ),
                accountName: Text(_name.isEmpty ? 'Pelanggan' : _name),
                accountEmail: Text(
                    _email.isEmpty ? UserInfoHelper.demoCustomerEmail : _email),
              ),
              ListTile(
                leading: const Icon(Icons.home_outlined),
                title: const Text('Beranda'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.receipt_long_outlined),
                title: const Text('Pesanan Saya'),
                onTap: () {
                  Navigator.pop(context);
                  _openOrders();
                },
              ),
              ListTile(
                leading: const Icon(Icons.local_laundry_service_outlined),
                title: const Text('Katalog Layanan'),
                onTap: () {
                  Navigator.pop(context);
                  _openCatalog();
                },
              ),
              const Spacer(),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title:
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                onTap: _logout,
              ),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadCustomerData,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3563E9), Color(0xFF6D8DFF)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.local_laundry_service,
                            color: Colors.white, size: 54),
                        const SizedBox(height: 16),
                        Text(
                          'Halo, $_name',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Buat pesanan laundry dan pantau status cucian sampai siap diambil.',
                          style: TextStyle(color: Colors.white70, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.45,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _CustomerStatCard(
                        title: 'Pesanan Aktif',
                        value: '$_activeOrderCount',
                        icon: Icons.pending_actions_outlined,
                      ),
                      _CustomerStatCard(
                        title: 'Siap Diambil',
                        value: '$_readyOrderCount',
                        icon: Icons.shopping_bag_outlined,
                      ),
                      _CustomerStatCard(
                        title: 'Total Pesanan',
                        value: '${_orders.length}',
                        icon: Icons.receipt_long_outlined,
                      ),
                      _CustomerStatCard(
                        title: 'Selesai',
                        value: _formatRupiah(_completedTotal),
                        icon: Icons.payments_outlined,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _CustomerMenuCard(
                    title: 'Buat Pesanan',
                    subtitle:
                        'Pilih layanan, masukkan berat, lalu sistem hitung total.',
                    icon: Icons.add_shopping_cart_outlined,
                    onTap: _createOrder,
                  ),
                  const SizedBox(height: 12),
                  _CustomerMenuCard(
                    title: 'Pesanan Saya',
                    subtitle: 'Lihat status cucian dan estimasi pengambilan.',
                    icon: Icons.receipt_long_outlined,
                    onTap: _openOrders,
                  ),
                  const SizedBox(height: 12),
                  _CustomerMenuCard(
                    title: 'Katalog Layanan',
                    subtitle:
                        'Cek daftar layanan, harga per kg, dan estimasi selesai.',
                    icon: Icons.local_laundry_service_outlined,
                    onTap: _openCatalog,
                  ),
                  if (_latestOrders.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _CustomerLatestOrders(orders: _latestOrders),
                  ],
                ],
              ),
            ),
    );
  }
}

class _CustomerStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;

  const _CustomerStatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFF3563E9)),
          const SizedBox(height: 12),
          Text(title,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
        ],
      ),
    );
  }
}

class _CustomerMenuCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _CustomerMenuCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF3563E9).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: const Color(0xFF3563E9)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: TextStyle(color: Colors.grey.shade600)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _CustomerLatestOrders extends StatelessWidget {
  final List<LaundryOrder> orders;

  const _CustomerLatestOrders({required this.orders});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE1E7F5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.history, color: Color(0xFF3563E9)),
              SizedBox(width: 10),
              Text(
                'Pesanan Terbaru',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...orders.map((order) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.serviceName,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          order.id,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _CustomerStatusBadge(status: order.status),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _CustomerStatusBadge extends StatelessWidget {
  final String status;

  const _CustomerStatusBadge({required this.status});

  Color get _color {
    switch (status) {
      case 'Selesai':
        return Colors.green;
      case 'Siap Diambil':
        return Colors.orange;
      case 'Disetrika':
        return Colors.purple;
      case 'Dicuci':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status,
        style:
            TextStyle(color: _color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}
