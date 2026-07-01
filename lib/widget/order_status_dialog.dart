import 'package:flutter/material.dart';

import '../model/laundry_order.dart';

Future<String?> showOrderStatusDialog(
  BuildContext context, {
  required String currentStatus,
}) async {
  final formKey = GlobalKey<FormState>();
  final customController = TextEditingController(
    text: LaundryOrder.statuses.contains(currentStatus) ? '' : currentStatus,
  );
  var selectedStatus =
      LaundryOrder.statuses.contains(currentStatus) ? currentStatus : 'Custom';

  final result = await showDialog<String>(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: const Text('Ubah Status'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...LaundryOrder.statuses.map((status) {
                        return ChoiceChip(
                          label: Text(status),
                          selected: selectedStatus == status,
                          onSelected: (_) {
                            setDialogState(() => selectedStatus = status);
                          },
                        );
                      }),
                      ChoiceChip(
                        label: const Text('Custom'),
                        selected: selectedStatus == 'Custom',
                        onSelected: (_) {
                          setDialogState(() => selectedStatus = 'Custom');
                        },
                      ),
                    ],
                  ),
                  if (selectedStatus == 'Custom') ...[
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: customController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Status Custom',
                        hintText: 'Contoh: Menunggu Pembayaran',
                        prefixIcon: Icon(Icons.edit_note),
                      ),
                      validator: (value) {
                        if (selectedStatus != 'Custom') return null;
                        if (value == null || value.trim().isEmpty) {
                          return 'Status custom tidak boleh kosong';
                        }
                        if (value.trim().length < 3) {
                          return 'Status minimal 3 karakter';
                        }
                        return null;
                      },
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () {
                  if (!formKey.currentState!.validate()) return;
                  final status = selectedStatus == 'Custom'
                      ? customController.text.trim()
                      : selectedStatus;
                  Navigator.pop(context, status);
                },
                child: const Text('Simpan'),
              ),
            ],
          );
        },
      );
    },
  );

  customController.dispose();
  return result;
}
