import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Baris pemilih periode: tombol mundur, nama periode, dan tombol maju.
///
/// Dipakai untuk memilih bulan di Buku Kas dan periode di Laporan.
class PeriodSelector extends StatelessWidget {
  /// Nama periode yang sedang ditampilkan, contoh: "Oktober 2026".
  final String label;

  /// Keterangan tombol mundur (dibaca pembaca layar dan tampil saat ditahan).
  final String previousTooltip;

  /// Keterangan tombol maju.
  final String nextTooltip;

  /// Dipanggil saat tombol mundur ditekan.
  final VoidCallback onPrevious;

  /// Dipanggil saat tombol maju ditekan.
  final VoidCallback onNext;

  const PeriodSelector({
    super.key,
    required this.label,
    required this.previousTooltip,
    required this.nextTooltip,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          iconSize: AppSizes.iconButton,
          tooltip: previousTooltip,
          onPressed: onPrevious,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        IconButton(
          iconSize: AppSizes.iconButton,
          tooltip: nextTooltip,
          onPressed: onNext,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
