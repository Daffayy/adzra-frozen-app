import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../formatters.dart';

/// Kolom tanggal. Kalau ditekan, [onTap] dipanggil untuk membuka pemilih tanggal.
class DateField extends StatelessWidget {
  /// Tanggal yang sedang dipilih.
  final DateTime date;

  /// Dipanggil saat kolom ditekan.
  final VoidCallback onTap;

  const DateField({super.key, required this.date, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: AppStrings.dateLabel,
          border: OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(formatDate(date)),
      ),
    );
  }
}

/// Membuka pemilih tanggal. Hasilnya tanggal terpilih (tanpa jam),
/// atau `null` kalau owner membatalkan.
///
/// Dipakai oleh semua form yang punya kolom tanggal.
Future<DateTime?> pickTransactionDate(
  BuildContext context,
  DateTime initialDate,
) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: DateTime(2020),
    lastDate: DateTime(DateTime.now().year + 1, 12, 31),
  );
  if (picked == null) {
    return null;
  }
  return DateTime(picked.year, picked.month, picked.day);
}
