import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_theme.dart';

/// Kolom isian untuk form produk, dengan tampilan yang seragam.
///
/// Kalau [isNumber] true, keypad angka dipakai dan hanya angka yang bisa diketik.
class FormTextField extends StatelessWidget {
  final TextEditingController controller;

  /// Tulisan label di atas kolom.
  final String label;

  /// Pesan kesalahan. `null` berarti tidak ada kesalahan.
  final String? errorText;

  /// Batas jumlah huruf atau angka yang boleh diketik.
  final int maxLength;

  /// True untuk kolom angka (harga atau stok).
  final bool isNumber;

  /// Tulisan di depan isian, contoh: "Rp ".
  final String? prefixText;

  /// Dipanggil setiap kali isi kolom berubah.
  final VoidCallback onChanged;

  const FormTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.errorText,
    required this.maxLength,
    required this.onChanged,
    this.isNumber = false,
    this.prefixText,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.spacing),
      child: TextField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        textCapitalization: isNumber
            ? TextCapitalization.none
            : TextCapitalization.words,
        inputFormatters: [
          if (isNumber) FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxLength),
        ],
        decoration: InputDecoration(
          labelText: label,
          prefixText: prefixText,
          errorText: errorText,
          border: const OutlineInputBorder(),
        ),
        onChanged: (_) => onChanged(),
      ),
    );
  }
}
