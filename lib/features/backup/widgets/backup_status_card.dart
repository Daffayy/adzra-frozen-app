import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';

/// Kartu status backup: tanggal backup terakhir dan pengingat.
class BackupStatusCard extends StatelessWidget {
  /// Waktu backup terakhir. `null` kalau belum pernah backup.
  final DateTime? lastBackup;

  /// Waktu sekarang. Diisi dari luar supaya mudah diuji.
  final DateTime now;

  /// Batas hari sejak backup terakhir sebelum pengingat muncul.
  static const int reminderAfterDays = 7;

  const BackupStatusCard({
    super.key,
    required this.lastBackup,
    required this.now,
  });

  /// Pengingat yang perlu ditampilkan. `null` kalau backup masih baru.
  String? get _reminder {
    final last = lastBackup;
    if (last == null) {
      return AppStrings.backupReminderNever;
    }
    final daysSince = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(last.year, last.month, last.day)).inDays;
    return daysSince > reminderAfterDays ? AppStrings.backupReminderOld : null;
  }

  @override
  Widget build(BuildContext context) {
    final last = lastBackup;
    final reminder = _reminder;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.spacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppStrings.lastBackupLabel),
            Text(
              last == null ? AppStrings.neverBackedUp : formatDate(last),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (reminder != null) ...[
              const SizedBox(height: AppSizes.spacing / 2),
              Text(
                reminder,
                style: const TextStyle(
                  color: AppColors.expense,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
