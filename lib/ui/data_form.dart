import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../helpers/service_repository.dart';
import '../model/laundry_service.dart';
import '../widget/success_dialog.dart';

class DataFormPage extends StatefulWidget {
  final LaundryService? service;

  const DataFormPage({super.key, this.service});

  @override
  State<DataFormPage> createState() => _DataFormPageState();
}

class _DataFormPageState extends State<DataFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _durationController = TextEditingController();
  bool _isLoading = false;

  bool get _isEditMode => widget.service != null;

  @override
  void initState() {
    super.initState();
    final service = widget.service;
    if (service != null) {
      _codeController.text = service.code;
      _nameController.text = service.name;
      _priceController.text = service.price.toString();
      _descriptionController.text = service.description;
      _durationController.text = service.duration;
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  Future<void> _saveData() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final code = _codeController.text.trim().toUpperCase();
    final isCodeExists = await ServiceRepository.isCodeExists(
      code,
      ignoredCode: widget.service?.code,
    );

    if (isCodeExists) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      await showFailedDialog(
        context,
        title: 'Kode Sudah Ada',
        message: 'Kode layanan tersebut sudah digunakan. Gunakan kode lain.',
      );
      return;
    }

    final service = LaundryService(
      code: code,
      name: _nameController.text.trim(),
      price: int.parse(_priceController.text.trim()),
      description: _descriptionController.text.trim(),
      duration: _durationController.text.trim(),
    );

    if (_isEditMode) {
      await ServiceRepository.updateService(widget.service!.code, service);
    } else {
      await ServiceRepository.addService(service);
    }

    if (!mounted) return;
    setState(() => _isLoading = false);

    await showSuccessDialog(
      context,
      title: _isEditMode ? 'Data Berhasil Diubah' : 'Data Berhasil Ditambahkan',
      message: _isEditMode
          ? 'Data layanan laundry berhasil diperbarui.'
          : 'Data layanan laundry baru berhasil disimpan.',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(_isEditMode ? 'Edit Layanan' : 'Tambah Layanan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE1E7F5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF3563E9).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          _isEditMode ? Icons.edit : Icons.add_business,
                          color: const Color(0xFF3563E9),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          _isEditMode
                              ? 'Data lama otomatis tampil. Ubah data sesuai kebutuhan.'
                              : 'Lengkapi form untuk menambahkan layanan baru.',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _codeController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Kode Layanan',
                    hintText: 'Contoh: LY005',
                    prefixIcon: Icon(Icons.qr_code_2),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Kode layanan tidak boleh kosong';
                    }
                    if (value.trim().length < 3) {
                      return 'Kode layanan minimal 3 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama Layanan',
                    hintText: 'Contoh: Cuci Sepatu',
                    prefixIcon: Icon(Icons.local_laundry_service),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama layanan tidak boleh kosong';
                    }
                    if (value.trim().length < 3) {
                      return 'Nama layanan minimal 3 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Harga per Kg',
                    hintText: 'Contoh: 12000',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Harga tidak boleh kosong';
                    }
                    final price = int.tryParse(value.trim());
                    if (price == null || price <= 0) {
                      return 'Harga harus berupa angka lebih dari 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _durationController,
                  decoration: const InputDecoration(
                    labelText: 'Durasi Pengerjaan',
                    hintText: 'Contoh: 1 hari',
                    prefixIcon: Icon(Icons.timer_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Durasi tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan',
                    alignLabelWithHint: true,
                    hintText: 'Tuliskan keterangan layanan',
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Keterangan tidak boleh kosong';
                    }
                    if (value.trim().length < 10) {
                      return 'Keterangan minimal 10 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _saveData,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : Icon(_isEditMode ? Icons.save_as : Icons.save),
                  label: Text(_isEditMode ? 'Ubah Data' : 'Simpan Data'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
