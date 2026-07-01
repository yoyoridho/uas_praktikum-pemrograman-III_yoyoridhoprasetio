import 'package:flutter/material.dart';

import '../helpers/order_repository.dart';
import '../helpers/user_info.dart';
import '../model/laundry_order.dart';
import '../widget/order_status_dialog.dart';
import '../widget/success_dialog.dart';
import 'order_detail.dart';
import 'order_form.dart';

class OrderPage extends StatefulWidget {
  final String? customerEmail;
  final bool customerMode;

  const OrderPage({
    super.key,
    this.customerEmail,
    this.customerMode = false,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  final _searchController = TextEditingController();
  List<LaundryOrder> _orders = [];
  String _statusFilter = 'Semua';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _searchController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    final orders = widget.customerMode && widget.customerEmail != null
        ? await OrderRepository.getOrdersByCustomer(widget.customerEmail!)
        : await OrderRepository.getOrders();
    if (!mounted) return;
    setState(() {
      _orders = orders;
      _isLoading = false;
    });
  }

  List<LaundryOrder> get _filteredOrders {
    final keyword = _searchController.text.trim().toLowerCase();

    return _orders.where((order) {
      final matchesStatus =
          _statusFilter == 'Semua' || order.status == _statusFilter;
      final matchesKeyword = keyword.isEmpty ||
          order.id.toLowerCase().contains(keyword) ||
          order.customerName.toLowerCase().contains(keyword) ||
          order.customerPhone.toLowerCase().contains(keyword) ||
          order.serviceName.toLowerCase().contains(keyword) ||
          order.status.toLowerCase().contains(keyword);
      return matchesStatus && matchesKeyword;
    }).toList();
  }

  int get _activeOrders => _orders.where((item) => item.isActive).length;

  int get _readyOrders =>
      _orders.where((item) => item.status == 'Siap Diambil').length;

  int get _completedRevenue {
    return _orders
        .where((item) => item.status == 'Selesai')
        .fold<int>(0, (total, item) => total + item.totalPrice);
  }

  List<String> get _statusOptions {
    final customStatuses = _orders
        .map((item) => item.status)
        .where((status) => !LaundryOrder.statuses.contains(status))
        .toSet()
        .toList()
      ..sort();
    return ['Semua', ...LaundryOrder.statuses, ...customStatuses];
  }

  Future<void> _openAddForm() async {
    final name = await UserInfoHelper.getCurrentName();
    final email = await UserInfoHelper.getCurrentEmail();
    final phone = await UserInfoHelper.getCurrentPhone();
    if (!mounted) return;
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OrderFormPage(
          customerMode: widget.customerMode,
          ownerEmail: widget.customerMode ? email : null,
          ownerName: widget.customerMode ? name : null,
          ownerPhone: widget.customerMode ? phone : null,
        ),
      ),
    );

    if (result == true) {
      await _loadOrders();
    }
  }

  Future<void> _openDetail(LaundryOrder order) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => OrderDetailPage(
          orderId: order.id,
          canManage: !widget.customerMode,
        ),
      ),
    );

    if (result == true) {
      await _loadOrders();
    }
  }

  Future<void> _changeStatus(LaundryOrder order) async {
    final status = await showOrderStatusDialog(
      context,
      currentStatus: order.status,
    );
    if (status == null || status == order.status) return;

    await OrderRepository.updateOrder(
      order.id,
      order.copyWith(status: status),
    );

    if (!mounted) return;
    await showSuccessDialog(
      context,
      title: 'Status Diperbarui',
      message: 'Status pesanan ${order.id} menjadi $status.',
    );
    await _loadOrders();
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

  String _formatWeight(double value) {
    return value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _filteredOrders;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.customerMode ? 'Pesanan Saya' : 'Pesanan Laundry'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddForm,
        backgroundColor: const Color(0xFF3563E9),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(widget.customerMode ? 'Pesan' : 'Pesanan'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                children: [
                  _OrderOverview(
                    activeOrders: _activeOrders,
                    readyOrders: _readyOrders,
                    completedTitle:
                        widget.customerMode ? 'Total Selesai' : 'Omzet Selesai',
                    completedRevenue: _formatRupiah(_completedRevenue),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: widget.customerMode
                          ? 'Cari nota, layanan, atau status...'
                          : 'Cari nota, pelanggan, layanan, atau status...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: _searchController.clear,
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _statusOptions.map((status) {
                        final isSelected = _statusFilter == status;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(status),
                            selected: isSelected,
                            onSelected: (_) {
                              setState(() => _statusFilter = status);
                            },
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE1E7F5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.list_alt, color: Color(0xFF3563E9)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Total data tampil: ${filteredOrders.length} pesanan',
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (filteredOrders.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.receipt_long_outlined,
                              size: 56, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('Pesanan tidak ditemukan.'),
                        ],
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        final order = filteredOrders[index];
                        return _OrderCard(
                          order: order,
                          formatRupiah: _formatRupiah,
                          formatWeight: _formatWeight,
                          formatDate: _formatDate,
                          canManage: !widget.customerMode,
                          onStatusTap: () => _changeStatus(order),
                          onTap: () => _openDetail(order),
                        );
                      },
                    ),
                ],
              ),
            ),
    );
  }
}

class _OrderOverview extends StatelessWidget {
  final int activeOrders;
  final int readyOrders;
  final String completedTitle;
  final String completedRevenue;

  const _OrderOverview({
    required this.activeOrders,
    required this.readyOrders,
    required this.completedTitle,
    required this.completedRevenue,
  });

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
        children: [
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  title: 'Aktif',
                  value: '$activeOrders',
                  icon: Icons.pending_actions_outlined,
                ),
              ),
              Expanded(
                child: _MiniStat(
                  title: 'Siap',
                  value: '$readyOrders',
                  icon: Icons.shopping_bag_outlined,
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _MiniStat(
            title: completedTitle,
            value: completedRevenue,
            icon: Icons.payments_outlined,
            alignCenter: false,
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool alignCenter;

  const _MiniStat({
    required this.title,
    required this.value,
    required this.icon,
    this.alignCenter = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment:
          alignCenter ? MainAxisAlignment.center : MainAxisAlignment.start,
      children: [
        Icon(icon, color: const Color(0xFF3563E9)),
        const SizedBox(width: 10),
        Flexible(
          child: Column(
            crossAxisAlignment: alignCenter
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              const SizedBox(height: 2),
              Text(
                value,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  final LaundryOrder order;
  final String Function(int value) formatRupiah;
  final String Function(double value) formatWeight;
  final String Function(DateTime date) formatDate;
  final bool canManage;
  final VoidCallback? onStatusTap;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.formatRupiah,
    required this.formatWeight,
    required this.formatDate,
    required this.canManage,
    this.onStatusTap,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE1E7F5)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 52,
                    width: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3563E9).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.receipt_long_outlined,
                      color: Color(0xFF3563E9),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(order.id,
                            style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  _StatusBadge(status: order.status),
                ],
              ),
              const SizedBox(height: 12),
              Text('${order.serviceName} - ${formatWeight(order.weightKg)} kg'),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Ambil: ${formatDate(order.pickupDate)}',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                  Text(
                    formatRupiah(order.totalPrice),
                    style: const TextStyle(
                      color: Color(0xFF3563E9),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (canManage) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onStatusTap,
                    icon: const Icon(Icons.sync_alt),
                    label: const Text('Ubah Status'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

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
            TextStyle(color: _color, fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }
}
