import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';

/// Satu langkah di petunjuk: ikon di kiri dan penjelasan singkat di kanan.
class IntroStep extends StatelessWidget {
  final IconData icon;

  /// Judul langkah, contoh: "1. Isi daftar produk".
  final String title;

  /// Penjelasan singkat langkah ini.
  final String description;

  const IntroStep({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 36, color: AppColors.primary),
            const SizedBox(width: AppSizes.spacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
