import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';

/// Dialog peringatan sebelum data diganti dari file backup.
///
/// Hasilnya `true` kalau owner menekan "Ya, Pulihkan", selain itu `false`.
Future<bool> confirmRestore(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        title: const Text(AppStrings.restoreConfirmTitle),
        content: const Text(AppStrings.restoreConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.expense),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text(AppStrings.restoreConfirmYes),
          ),
        ],
      );
    },
  );
  return result ?? false;
}
