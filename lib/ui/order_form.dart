import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../helpers/order_repository.dart';
import '../helpers/service_repository.dart';
import '../model/laundry_order.dart';
import '../model/laundry_service.dart';
import '../widget/success_dialog.dart';

class OrderFormPage extends StatefulWidget {
  final LaundryOrder? order;
  final String? ownerEmail;
  final String? ownerName;
  final String? ownerPhone;
  final bool customerMode;

  const OrderFormPage({
    super.key,
    this.order,
    this.ownerEmail,
    this.ownerName,
    this.ownerPhone,
    this.customerMode = false,
  });

  @override
  State<OrderFormPage> createState() => _OrderFormPageState();
}

class _OrderFormPageState extends State<OrderFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _customerEmailController = TextEditingController();
  final _customerNameController = TextEditingController();
  final _customerPhoneController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();
  List<LaundryService> _services = [];
  String? _selectedServiceCode;
  String _status = LaundryOrder.statuses.first;
  bool _isLoading = true;
  bool _isSaving = false;

  bool get _isEditMode => widget.order != null;

  LaundryService? get _selectedService {
    for (final service in _services) {
      if (service.code == _selectedServiceCode) return service;
    }
    return null;
  }

  double get _weightKg {
    return double.tryParse(
            _weightController.text.trim().replaceAll(',', '.')) ??
        0;
  }

  int get _estimatedTotal {
    final service = _selectedService;
    if (service == null || _weightKg <= 0) return 0;
    return (service.price * _weightKg).round();
  }

  List<String> get _statusOptions {
    if (LaundryOrder.statuses.contains(_status)) return LaundryOrder.statuses;
    return [...LaundryOrder.statuses, _status];
  }

  DateTime get _estimatedPickupDate {
    final service = _selectedService;
    final baseDate = widget.order?.createdAt ?? DateTime.now();
    final durationDays = _durationDaysFromText(service?.duration ?? '2 hari');
    return baseDate.add(Duration(days: durationDays));
  }

  @override
  void initState() {
    super.initState();
    _weightController.addListener(() => setState(() {}));
    _loadInitialData();
  }

  @override
  void dispose() {
    _customerEmailController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _weightController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final services = await ServiceRepository.getServices();
    final order = widget.order;

    if (order != null) {
      _customerEmailController.text = order.customerEmail;
      _customerNameController.text = order.customerName;
      _customerPhoneController.text = order.customerPhone;
      _weightController.text = _formatWeight(order.weightKg);
      _notesController.text = order.notes;
      _status = order.status.trim().isEmpty
          ? LaundryOrder.statuses.first
          : order.status.trim();
    } else if (widget.customerMode) {
      _customerEmailController.text = widget.ownerEmail ?? '';
      _customerNameController.text = widget.ownerName ?? '';
      _customerPhoneController.text = widget.ownerPhone ?? '';
      _status = LaundryOrder.statuses.first;
    }

    final selectedCode = order?.serviceCode;
    final codeExists = services.any((item) => item.code == selectedCode);

    if (!mounted) return;
    setState(() {
      _services = services;
      _selectedServiceCode = codeExists
          ? selectedCode
          : services.isEmpty
              ? null
              : services.first.code;
      _isLoading = false;
    });
  }

  Future<void> _saveOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final service = _selectedService;
    if (service == null) {
      await showFailedDialog(
        context,
        title: 'Layanan Belum Tersedia',
        message:
            'Tambahkan data layanan terlebih dahulu sebelum membuat pesanan.',
      );
      return;
    }

    setState(() => _isSaving = true);
    await Future<void>.delayed(const Duration(milliseconds: 400));

    final oldOrder = widget.order;
    final createdAt = oldOrder?.createdAt ?? DateTime.now();
    final customerEmail = widget.customerMode
        ? (oldOrder?.customerEmail ?? widget.ownerEmail ?? '')
        : _customerEmailController.text.trim().toLowerCase();
    final order = LaundryOrder(
      id: oldOrder?.id ?? await OrderRepository.generateOrderId(),
      customerEmail: customerEmail,
      customerName: _customerNameController.text.trim(),
      customerPhone: _customerPhoneController.text.trim(),
      serviceCode: service.code,
      serviceName: service.name,
      servicePrice: service.price,
      weightKg: _weightKg,
      notes: _notesController.text.trim(),
      status: widget.customerMode ? (oldOrder?.status ?? 'Baru') : _status,
      createdAt: createdAt,
      pickupDate: _estimatedPickupDate,
    );

    if (_isEditMode) {
      await OrderRepository.updateOrder(oldOrder!.id, order);
    } else {
      await OrderRepository.addOrder(order);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    await showSuccessDialog(
      context,
      title: _isEditMode ? 'Pesanan Diperbarui' : 'Pesanan Dibuat',
      message: _isEditMode
          ? 'Data pesanan laundry berhasil diperbarui.'
          : 'Pesanan baru berhasil dicatat dan masuk antrean.',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  int _durationDaysFromText(String text) {
    final match = RegExp(r'\d+').firstMatch(text);
    return int.tryParse(match?.group(0) ?? '') ?? 2;
  }

  String _formatWeight(double value) {
    return value.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode
              ? 'Edit Pesanan'
              : widget.customerMode
                  ? 'Buat Pesanan'
                  : 'Tambah Pesanan',
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _services.isEmpty
              ? _EmptyServiceMessage(onBack: () => Navigator.pop(context))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _OrderSummaryCard(
                            serviceName: _selectedService?.name ?? '-',
                            price: _selectedService?.price ?? 0,
                            total: _estimatedTotal,
                            pickupDate: _estimatedPickupDate,
                            formatRupiah: _formatRupiah,
                            formatDate: _formatDate,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _customerNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Nama Pelanggan',
                              hintText: 'Contoh: Ukri',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama pelanggan tidak boleh kosong';
                              }
                              if (value.trim().length < 3) {
                                return 'Nama pelanggan minimal 3 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _customerPhoneController,
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9+]')),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Nomor HP',
                              hintText: 'Contoh: 081234567890',
                              prefixIcon: Icon(Icons.phone_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nomor HP tidak boleh kosong';
                              }
                              if (value.trim().length < 8) {
                                return 'Nomor HP minimal 8 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          if (!widget.customerMode) ...[
                            TextFormField(
                              controller: _customerEmailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email Pelanggan',
                                hintText: 'Opsional, untuk akun pelanggan',
                                prefixIcon: Icon(Icons.email_outlined),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null;
                                }
                                if (!value.contains('@')) {
                                  return 'Format email tidak valid';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                          DropdownButtonFormField<String>(
                            initialValue: _selectedServiceCode,
                            decoration: const InputDecoration(
                              labelText: 'Pilih Layanan',
                              prefixIcon: Icon(Icons.local_laundry_service),
                            ),
                            items: _services.map((service) {
                              return DropdownMenuItem(
                                value: service.code,
                                child: Text(
                                    '${service.name} - ${_formatRupiah(service.price)}/kg'),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() => _selectedServiceCode = value);
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Layanan harus dipilih';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _weightController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'[0-9,.]')),
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Berat Cucian (Kg)',
                              hintText: 'Contoh: 3.5',
                              prefixIcon: Icon(Icons.scale_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Berat cucian tidak boleh kosong';
                              }
                              final weight = double.tryParse(
                                value.trim().replaceAll(',', '.'),
                              );
                              if (weight == null || weight <= 0) {
                                return 'Berat harus berupa angka lebih dari 0';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          if (!widget.customerMode) ...[
                            DropdownButtonFormField<String>(
                              initialValue: _status,
                              decoration: const InputDecoration(
                                labelText: 'Status Pesanan',
                                prefixIcon: Icon(Icons.task_alt_outlined),
                              ),
                              items: _statusOptions.map((status) {
                                return DropdownMenuItem(
                                  value: status,
                                  child: Text(status),
                                );
                              }).toList(),
                              onChanged: (value) {
                                if (value == null) return;
                                setState(() => _status = value);
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextFormField(
                            controller: _notesController,
                            minLines: 3,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              labelText: 'Catatan',
                              alignLabelWithHint: true,
                              hintText: 'Contoh: pakaian putih dipisah',
                              prefixIcon: Icon(Icons.notes_outlined),
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: _isSaving ? null : _saveOrder,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Icon(_isEditMode
                                    ? Icons.save_as
                                    : Icons.receipt_long),
                            label: Text(_isEditMode
                                ? 'Ubah Pesanan'
                                : 'Simpan Pesanan'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}

class _OrderSummaryCard extends StatelessWidget {
  final String serviceName;
  final int price;
  final int total;
  final DateTime pickupDate;
  final String Function(int value) formatRupiah;
  final String Function(DateTime date) formatDate;

  const _OrderSummaryCard({
    required this.serviceName,
    required this.price,
    required this.total,
    required this.pickupDate,
    required this.formatRupiah,
    required this.formatDate,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF3563E9).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.receipt_long_outlined,
                  color: Color(0xFF3563E9),
                ),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Text(
                  'Ringkasan Nota',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SummaryLine(label: 'Layanan', value: serviceName),
          _SummaryLine(label: 'Harga', value: '${formatRupiah(price)}/kg'),
          _SummaryLine(label: 'Estimasi Ambil', value: formatDate(pickupDate)),
          const Divider(height: 24),
          Row(
            children: [
              Text('Total', style: TextStyle(color: Colors.grey.shade700)),
              const Spacer(),
              Text(
                formatRupiah(total),
                style: const TextStyle(
                  color: Color(0xFF3563E9),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  final String label;
  final String value;

  const _SummaryLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: Colors.grey.shade700)),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyServiceMessage extends StatelessWidget {
  final VoidCallback onBack;

  const _EmptyServiceMessage({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.inventory_2_outlined,
                size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            const Text(
              'Belum ada layanan laundry.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Tambahkan layanan dan harga lebih dulu sebelum membuat pesanan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: onBack,
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}
