import 'package:flutter/material.dart';

import '../helpers/order_repository.dart';
import '../model/laundry_order.dart';
import '../widget/order_status_dialog.dart';
import '../widget/success_dialog.dart';
import '../widget/warning_dialog.dart';
import 'order_form.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;
  final bool canManage;

  const OrderDetailPage({
    super.key,
    required this.orderId,
    this.canManage = true,
  });

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  LaundryOrder? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final order = await OrderRepository.findById(widget.orderId);
    if (!mounted) return;
    setState(() {
      _order = order;
      _isLoading = false;
    });
  }

  Future<void> _editOrder() async {
    final order = _order;
    if (order == null) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => OrderFormPage(order: order)),
    );

    if (result == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteOrder() async {
    final order = _order;
    if (order == null) return;

    final confirm = await showWarningDialog(
      context,
      title: 'Hapus Pesanan',
      message: 'Apakah Anda yakin ingin menghapus pesanan ${order.id}?',
    );

    if (!confirm) return;

    await OrderRepository.deleteOrder(order.id);
    if (!mounted) return;

    await showSuccessDialog(
      context,
      title: 'Pesanan Dihapus',
      message: 'Data pesanan laundry berhasil dihapus.',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  Future<void> _changeStatus() async {
    final order = _order;
    if (order == null) return;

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
      message: 'Pesanan ${order.id} sekarang berstatus $status.',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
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
    final order = _order;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Pesanan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : order == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('Data pesanan tidak ditemukan.'),
                        const SizedBox(height: 18),
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Kembali'),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 14,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Container(
                            height: 86,
                            width: 86,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3563E9)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              color: Color(0xFF3563E9),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            order.customerName,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Text(order.id,
                              style: TextStyle(color: Colors.grey.shade700)),
                          const SizedBox(height: 12),
                          _StatusBadge(status: order.status),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _DetailItem(
                      icon: Icons.email_outlined,
                      title: 'Email Pelanggan',
                      value: order.customerEmail.isEmpty
                          ? '-'
                          : order.customerEmail,
                    ),
                    _DetailItem(
                      icon: Icons.phone_outlined,
                      title: 'Nomor HP',
                      value: order.customerPhone,
                    ),
                    _DetailItem(
                      icon: Icons.local_laundry_service,
                      title: 'Layanan',
                      value: '${order.serviceName} (${order.serviceCode})',
                    ),
                    _DetailItem(
                      icon: Icons.payments_outlined,
                      title: 'Harga Layanan',
                      value: '${_formatRupiah(order.servicePrice)}/kg',
                    ),
                    _DetailItem(
                      icon: Icons.scale_outlined,
                      title: 'Berat Cucian',
                      value: '${_formatWeight(order.weightKg)} kg',
                    ),
                    _DetailItem(
                      icon: Icons.receipt_long,
                      title: 'Total Bayar',
                      value: _formatRupiah(order.totalPrice),
                    ),
                    _DetailItem(
                      icon: Icons.event_available_outlined,
                      title: 'Tanggal Masuk',
                      value: _formatDate(order.createdAt),
                    ),
                    _DetailItem(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Estimasi Ambil',
                      value: _formatDate(order.pickupDate),
                    ),
                    _DetailItem(
                      icon: Icons.notes_outlined,
                      title: 'Catatan',
                      value: order.notes.isEmpty ? '-' : order.notes,
                    ),
                    const SizedBox(height: 24),
                    if (widget.canManage) ...[
                      ElevatedButton.icon(
                        onPressed: _changeStatus,
                        icon: const Icon(Icons.sync_alt),
                        label: const Text('Ubah Status'),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (widget.canManage) ...[
                      OutlinedButton.icon(
                        onPressed: _editOrder,
                        icon: const Icon(Icons.edit),
                        label: const Text('Edit Pesanan'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _deleteOrder,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Hapus Pesanan'),
                      ),
                    ] else
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE1E7F5)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: Color(0xFF3563E9)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Status pesanan diperbarui oleh pengelola laundry.',
                                style: TextStyle(color: Colors.grey.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _DetailItem({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE1E7F5)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF3563E9).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF3563E9)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, height: 1.4)),
              ],
            ),
          ),
        ],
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status,
        style: TextStyle(color: _color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
