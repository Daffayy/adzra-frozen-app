import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Kartu saldo awal bulan, dengan tombol Ubah.
class OpeningBalanceCard extends StatelessWidget {
  /// Saldo awal bulan ini.
  final int openingBalance;

  /// True kalau owner sudah mengisi sendiri, false kalau terisi otomatis.
  final bool isSetByOwner;

  /// Dipanggil saat tombol Ubah ditekan.
  final VoidCallback onEdit;

  const OpeningBalanceCard({
    super.key,
    required this.openingBalance,
    required this.isSetByOwner,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(AppStrings.openingBalance),
                  Text(
                    formatRupiah(openingBalance),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    isSetByOwner
                        ? AppStrings.openingBalanceManual
                        : AppStrings.openingBalanceAuto,
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, AppSizes.buttonHeight),
              ),
              child: const Text(AppStrings.changeButton),
            ),
          ],
        ),
      ),
    );
  }
}
