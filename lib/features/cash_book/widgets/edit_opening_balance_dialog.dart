import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_strings.dart';

/// Kotak dialog untuk mengisi saldo awal.
///
/// Hasilnya (saat menekan Simpan) adalah angka rupiah. Kalau ditutup lewat
/// Batal, hasilnya `null`.
class EditOpeningBalanceDialog extends StatefulWidget {
  /// Saldo awal saat ini, ditampilkan sebagai isi awal kolom.
  final int currentBalance;

  const EditOpeningBalanceDialog({super.key, required this.currentBalance});

  @override
  State<EditOpeningBalanceDialog> createState() =>
      _EditOpeningBalanceDialogState();
}

class _EditOpeningBalanceDialogState extends State<EditOpeningBalanceDialog> {
  late final TextEditingController _controller;

  /// Pesan kesalahan di bawah kolom. `null` berarti tidak ada kesalahan.
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: '${widget.currentBalance}');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Memeriksa isi kolom. Kalau benar, dialog ditutup dengan angkanya.
  void _submit() {
    final value = int.tryParse(_controller.text);
    if (value == null) {
      setState(() => _errorText = AppStrings.invalidNumber);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.editOpeningTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        // Hanya angka yang boleh diketik, maksimal 12 digit.
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(12),
        ],
        decoration: InputDecoration(
          labelText: AppStrings.openingBalanceHint,
          prefixText: 'Rp ',
          errorText: _errorText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(onPressed: _submit, child: const Text(AppStrings.save)),
      ],
    );
  }
}
