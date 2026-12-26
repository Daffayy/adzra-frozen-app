import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../backup/screens/backup_screen.dart';
import '../../product/screens/product_list_screen.dart';

/// Tab Lainnya: daftar menu tambahan.
///
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  /// Membuka layar daftar produk.
  void _openProducts(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const ProductListScreen()));
  }

  /// Membuka layar backup dan pulihkan data.
  void _openBackup(BuildContext context) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const BackupScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabMore)),
      body: ListView(
        children: [
          ListTile(
            minTileHeight: 72,
            leading: const Icon(Icons.inventory_2, size: 32),
            title: const Text(AppStrings.productMenu),
            trailing: const Icon(Icons.chevron_right, size: 32),
            onTap: () => _openProducts(context),
          ),
          const Divider(height: 1),
          ListTile(
            minTileHeight: 72,
            leading: const Icon(Icons.backup, size: 32),
            title: const Text(AppStrings.backupMenu),
            trailing: const Icon(Icons.chevron_right, size: 32),
            onTap: () => _openBackup(context),
          ),
        ],
      ),
    );
  }
}
