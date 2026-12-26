import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../data/providers/data_providers.dart';
import '../../../data/services/backup_service.dart';
import '../providers/backup_providers.dart';
import '../widgets/backup_status_card.dart';
import '../widgets/confirm_restore_dialog.dart';

/// Layar backup dan pulihkan data.
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  /// True selama backup atau restore berjalan. Mencegah tombol tertekan dua kali.
  bool _isBusy = false;

  /// Membuat backup lalu membuka menu bagikan.
  Future<void> _backup() async {
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(backupServiceProvider);

    setState(() => _isBusy = true);
    try {
      await service.createBackup();
      ref.invalidate(lastBackupProvider);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.backupError)),
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  /// Meminta konfirmasi, memilih file, lalu mengganti seluruh data.
  Future<void> _restore() async {
    final confirmed = await confirmRestore(context);
    if (!confirmed || !mounted) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(backupServiceProvider);
    final path = await ref.read(backupFilePickerProvider).pickBackupFile();
    if (path == null) {
      return;
    }

    setState(() => _isBusy = true);
    try {
      await service.restoreFrom(path);
      // Database lama sudah ditutup. Membuat ulang provider membuka database
      // baru dan memuat ulang semua layar yang membaca data.
      ref.invalidate(databaseProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.restoreSuccess)),
      );
    } on InvalidBackupException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(_invalidMessage(error.reason))),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text(AppStrings.restoreError)),
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  /// Pesan untuk owner sesuai alasan file ditolak.
  String _invalidMessage(InvalidBackupReason reason) {
    switch (reason) {
      case InvalidBackupReason.newerVersion:
        return AppStrings.restoreNewerVersion;
      case InvalidBackupReason.damaged:
        return AppStrings.restoreDamaged;
      case InvalidBackupReason.notDatabase:
      case InvalidBackupReason.notFromThisApp:
        return AppStrings.restoreInvalidFile;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lastBackup = ref.watch(lastBackupProvider);

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.backupTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.spacing),
        children: [
          lastBackup.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text(AppStrings.loadError),
            data: (time) =>
                BackupStatusCard(lastBackup: time, now: DateTime.now()),
          ),
          const SizedBox(height: AppSizes.spacing),
          const Text(AppStrings.backupHint),
          const SizedBox(height: AppSizes.spacing),
          ElevatedButton.icon(
            onPressed: _isBusy ? null : _backup,
            icon: const Icon(Icons.backup),
            label: const Text(AppStrings.backupNow),
          ),
          const SizedBox(height: AppSizes.spacing * 2),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
            ),
            onPressed: _isBusy ? null : _restore,
            icon: const Icon(Icons.restore),
            label: const Text(AppStrings.restoreNow),
          ),
        ],
      ),
    );
  }
}
