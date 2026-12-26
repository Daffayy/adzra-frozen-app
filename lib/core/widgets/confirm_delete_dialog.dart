import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../app_theme.dart';

/// Dialog konfirmasi sebelum menghapus catatan.
///
/// Hasilnya `true` kalau owner menekan Hapus, selain itu `false`.
Future<bool> confirmDelete(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text(AppStrings.deleteConfirmTitle),
        content: const Text(AppStrings.deleteConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.delete),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
