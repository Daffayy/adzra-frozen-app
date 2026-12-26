import 'package:flutter/material.dart';

import '../app_strings.dart';
import '../app_theme.dart';

/// Layar sementara untuk halaman yang belum dibuat.
///
/// Dipakai oleh empat tab sampai fiturnya dikerjakan di task berikutnya.
class ComingSoonScreen extends StatelessWidget {
  /// Judul yang tampil di bagian atas layar.
  final String title;

  const ComingSoonScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSizes.spacing),
          child: Text(
            AppStrings.comingSoon,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: AppSizes.bodyFont),
          ),
        ),
      ),
    );
  }
}
