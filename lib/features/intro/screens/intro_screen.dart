import 'package:flutter/material.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../widgets/intro_step.dart';

/// Petunjuk singkat yang tampil saat aplikasi dibuka untuk pertama kali.
class IntroScreen extends StatelessWidget {
  /// Dipanggil saat tombol "Mengerti, Mulai" ditekan.
  final VoidCallback onDone;

  const IntroScreen({super.key, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.introTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.spacing),
        children: const [
          Padding(
            padding: EdgeInsets.only(bottom: AppSizes.spacing),
            child: Text(AppStrings.introWelcome),
          ),
          IntroStep(
            icon: Icons.inventory_2,
            title: AppStrings.introStepProductsTitle,
            description: AppStrings.introStepProducts,
          ),
          IntroStep(
            icon: Icons.account_balance_wallet,
            title: AppStrings.introStepBalanceTitle,
            description: AppStrings.introStepBalance,
          ),
          IntroStep(
            icon: Icons.edit_note,
            title: AppStrings.introStepRecordTitle,
            description: AppStrings.introStepRecord,
          ),
          IntroStep(
            icon: Icons.bar_chart,
            title: AppStrings.introStepReportTitle,
            description: AppStrings.introStepReport,
          ),
          IntroStep(
            icon: Icons.backup,
            title: AppStrings.introStepBackupTitle,
            description: AppStrings.introStepBackup,
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.spacing),
          child: ElevatedButton(
            onPressed: onDone,
            child: const Text(AppStrings.introStart),
          ),
        ),
      ),
    );
  }
}
