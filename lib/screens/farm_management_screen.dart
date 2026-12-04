import 'package:material_ui/material_ui.dart';

import '../models/farm_finance.dart';
import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class FarmManagementScreen extends StatelessWidget {
  const FarmManagementScreen({
    required this.records,
    required this.expenses,
    super.key,
  });

  final List<HarvestRecord> records;
  final List<FarmExpense> expenses;

  double get _totalRevenue => records.fold<double>(
    0,
    (total, record) =>
        total + record.calculation.totalKg * (record.salePricePerKg ?? 0),
  );

  double get _totalExpenses => expenses.fold<double>(
    0,
    (total, expense) => total + expense.amount,
  );

  double get _fixedExpenses => expenses
      .where((expense) => expense.nature == FarmExpenseNature.fixed)
      .fold<double>(0, (total, expense) => total + expense.amount);

  double get _otherExpenses => _totalExpenses - _fixedExpenses;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      const SectionHeading(
        'تقارير المزرعة',
        subtitle: 'ملخص إيرادات المحاصيل والمصروفات وصافي العائد',
        icon: Icons.bar_chart_outlined,
      ),
      const SizedBox(height: 14),
      SurfaceCard(
        color: hasadGreen,
        borderColor: hasadGreen,
        child: Column(
          children: [
            _ReportMetric(
              label: 'إجمالي الإيرادات',
              value: _money(_totalRevenue),
              color: Colors.white,
            ),
            const Divider(color: Color(0x55FFFFFF), height: 20),
            _ReportMetric(
              label: 'إجمالي المصروفات',
              value: _money(_totalExpenses),
              color: Colors.white,
            ),
            const Divider(color: Color(0x55FFFFFF), height: 20),
            _ReportMetric(
              label: 'صافي عائد الحصاد',
              value: _money(_totalRevenue - _totalExpenses),
              color: Colors.white,
              emphasize: true,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              'الإيرادات حسب سجل الحصاد',
              subtitle: 'كل سجل يُحسب بسعر البيع المحفوظ له',
              icon: Icons.trending_up,
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              const NoticeBox(
                text: 'احفظ سجلات المحاصيل أولاً حتى تتمكن من تقدير الإيرادات.',
                icon: Icons.info_outline,
              )
            else
              ...records.map((record) => _revenueRow(context, record)),
          ],
        ),
      ),
      const SizedBox(height: 14),
      SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(
              'تفصيل المصروفات',
              icon: Icons.receipt_long_outlined,
            ),
            const SizedBox(height: 10),
            _ReportMetric(
              label: 'المصروفات الثابتة',
              value: _money(_fixedExpenses),
            ),
            _ReportMetric(
              label: 'المصروفات الأخرى',
              value: _money(_otherExpenses),
            ),
            if (expenses.isEmpty) ...[
              const SizedBox(height: 8),
              const Text('لم تُسجل مصروفات بعد.'),
            ],
          ],
        ),
      ),
      const SizedBox(height: 10),
      const NoticeBox(
        text:
            'الإيرادات التقديرية تُحسب من سعر البيع المحفوظ لكل سجل. السجلات دون سعر بيع محفوظ تُحسب بإيراد صفر.',
        icon: Icons.info_outline,
      ),
    ],
  );

  Widget _revenueRow(BuildContext context, HarvestRecord record) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.crop,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${formatAmount(record.calculation.totalKg)} كجم · ${formatDate(record.harvestedAt)}',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: hasadMuted),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  record.salePricePerKg == null
                      ? 'السعر غير محدد'
                      : '${formatAmount(record.salePricePerKg!)} / كجم',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Text(
                  'سعر البيع',
                  style: TextStyle(color: hasadMuted, fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'إيراد هذا السجل: ${_money(record.calculation.totalKg * (record.salePricePerKg ?? 0))}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: hasadGreen),
          ),
        ),
      ],
    ),
  );

  String _money(double amount) => '${formatAmount(amount)} وحدة نقدية';
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({
    required this.label,
    required this.value,
    this.color = hasadInk,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.normal,
            fontSize: emphasize ? 17 : null,
          ),
        ),
      ],
    ),
  );
}
