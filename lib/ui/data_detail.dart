import 'package:flutter/material.dart';

import '../helpers/service_repository.dart';
import '../model/laundry_service.dart';
import '../widget/success_dialog.dart';
import '../widget/warning_dialog.dart';
import 'data_form.dart';

class DataDetailPage extends StatefulWidget {
  final String serviceCode;

  const DataDetailPage({super.key, required this.serviceCode});

  @override
  State<DataDetailPage> createState() => _DataDetailPageState();
}

class _DataDetailPageState extends State<DataDetailPage> {
  LaundryService? _service;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final service = await ServiceRepository.findByCode(widget.serviceCode);
    if (!mounted) return;
    setState(() {
      _service = service;
      _isLoading = false;
    });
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
    return 'Rp$buffer/kg';
  }

  Future<void> _editData() async {
    final service = _service;
    if (service == null) return;

    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DataFormPage(service: service)),
    );

    if (result == true) {
      if (!mounted) return;
      Navigator.pop(context, true);
    }
  }

  Future<void> _deleteData() async {
    if (_service == null) return;

    final confirm = await showWarningDialog(
      context,
      title: 'Hapus Data',
      message: 'Apakah Anda yakin ingin menghapus layanan ${_service!.name}?',
    );

    if (!confirm) return;

    await ServiceRepository.deleteService(_service!.code);
    if (!mounted) return;

    await showSuccessDialog(
      context,
      title: 'Data Dihapus',
      message: 'Data layanan laundry berhasil dihapus.',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final service = _service;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Layanan')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : service == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 64, color: Colors.grey),
                        const SizedBox(height: 12),
                        const Text('Data layanan tidak ditemukan.'),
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
                              Icons.local_laundry_service,
                              color: Color(0xFF3563E9),
                              size: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            service.name,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3563E9)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(50),
                            ),
                            child: Text(
                              service.code,
                              style: const TextStyle(
                                color: Color(0xFF3563E9),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    _DetailItem(
                      icon: Icons.qr_code_2,
                      title: 'Kode Layanan',
                      value: service.code,
                    ),
                    _DetailItem(
                      icon: Icons.local_laundry_service,
                      title: 'Nama Layanan',
                      value: service.name,
                    ),
                    _DetailItem(
                      icon: Icons.payments_outlined,
                      title: 'Harga',
                      value: _formatRupiah(service.price),
                    ),
                    _DetailItem(
                      icon: Icons.timer_outlined,
                      title: 'Durasi',
                      value: service.duration,
                    ),
                    _DetailItem(
                      icon: Icons.description_outlined,
                      title: 'Keterangan',
                      value: service.description,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: _editData,
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Data'),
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
                      onPressed: _deleteData,
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Hapus Data'),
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
