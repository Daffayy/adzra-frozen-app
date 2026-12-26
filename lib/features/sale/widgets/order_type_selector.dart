import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/describe_transaction.dart';
import '../../../data/database/tables.dart';

/// Dua pilihan besar untuk jenis pesanan: datang ke toko atau diantar.
///
/// Pilihan yang aktif diberi warna dan tanda centang. Pilihan turun ke baris
/// berikutnya kalau layar sempit atau huruf diperbesar.
class OrderTypeSelector extends StatelessWidget {
  /// Jenis pesanan yang sedang dipilih.
  final OrderType selected;

  /// Dipanggil saat owner memilih jenis lain.
  final void Function(OrderType orderType) onSelected;

  const OrderTypeSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          AppStrings.orderTypeLabel,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSizes.spacing / 2),
        Wrap(
          spacing: AppSizes.spacing / 2,
          runSpacing: AppSizes.spacing / 2,
          children: [
            for (final orderType in OrderType.values)
              ChoiceChip(
                // Tinggi dibuat besar supaya mudah ditekan.
                padding: const EdgeInsets.symmetric(vertical: 14),
                labelStyle: const TextStyle(
                  fontSize: AppSizes.bodyFont,
                  fontWeight: FontWeight.bold,
                ),
                label: Text(orderTypeName(orderType)),
                selected: orderType == selected,
                onSelected: (_) => onSelected(orderType),
              ),
          ],
        ),
      ],
    );
  }
}
