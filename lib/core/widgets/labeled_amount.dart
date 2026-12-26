import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Satu baris berisi label di kiri dan nominal di kanan.
///
/// Kalau layar sempit atau huruf diperbesar sampai keduanya tidak muat dalam
/// satu baris, nominal turun ke baris berikutnya (tidak terpotong).
class LabeledAmount extends StatelessWidget {
  /// Tulisan di kiri, contoh: "Total Uang Masuk".
  final String label;

  /// Nominal yang sudah diformat, contoh: "Rp 500.000".
  final String value;

  /// Gaya tulisan nominal (warna, ukuran, tebal).
  final TextStyle? valueStyle;

  const LabeledAmount({
    super.key,
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSizes.spacing / 2,
      runSpacing: AppSizes.spacing / 4,
      children: [
        Text(label),
        Text(value, style: valueStyle),
      ],
    );
  }
}
