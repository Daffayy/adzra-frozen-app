import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/app_strings.dart';
import '../../../core/app_theme.dart';
import '../../../core/report_period_label.dart';
import '../../../core/widgets/period_selector.dart';
import '../providers/report_providers.dart';
import '../widgets/export_buttons.dart';
import '../widgets/period_type_selector.dart';
import '../widgets/report_bar_chart.dart';
import '../widgets/report_summary.dart';

/// Tab Laporan: laporan harian, mingguan, atau bulanan beserta grafiknya,
/// dan tombol untuk mengirimnya sebagai PDF atau Excel.
///
class ReportScreen extends ConsumerWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(reportPeriodProvider);
    final notifier = ref.read(reportPeriodProvider.notifier);
    final report = ref.watch(reportProvider(period));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabReport)),
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.spacing),
        children: [
          PeriodTypeSelector(
            selected: period.type,
            onSelected: notifier.selectType,
          ),
          const SizedBox(height: AppSizes.spacing),
          PeriodSelector(
            label: reportPeriodLabel(period),
            previousTooltip: AppStrings.previousPeriod,
            nextTooltip: AppStrings.nextPeriod,
            onPrevious: notifier.goToPrevious,
            onNext: notifier.goToNext,
          ),
          const SizedBox(height: AppSizes.spacing),
          report.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(child: Text(AppStrings.loadError)),
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ReportSummary(report: data),
                const SizedBox(height: AppSizes.spacing),
                if (data.transactionCount == 0)
                  const Padding(
                    padding: EdgeInsets.all(AppSizes.spacing),
                    child: Text(
                      AppStrings.reportEmpty,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ReportBarChart(report: data),
                const SizedBox(height: AppSizes.spacing * 1.5),
                ExportButtons(
                  period: period,
                  enabled: data.transactionCount > 0,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
