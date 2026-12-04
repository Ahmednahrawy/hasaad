import 'package:material_ui/material_ui.dart';

import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class DistributionScreen extends StatefulWidget {
  const DistributionScreen({
    required this.record,
    required this.onOpenReceipt,
    super.key,
  });

  final HarvestRecord record;
  final VoidCallback onOpenReceipt;

  @override
  State<DistributionScreen> createState() => _DistributionScreenState();
}

class _DistributionScreenState extends State<DistributionScreen> {
  bool _inKind = true;
  double _portion = 1;
  String _recipient = _recipients.first;
  final _priceController = TextEditingController();

  static const _recipients = [
    'الفقراء',
    'المساكين',
    'الغارمون',
    'ابن السبيل',
    'مصرف آخر وفق توجيه جهة موثوقة',
  ];

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dueKg = widget.record.calculation.dueKg;
    final allocatedKg = dueKg * _portion;
    final price = parseLocalizedNumber(_priceController.text);
    final calculatedCashValue =
        price != null && price.isFinite && price > 0 ? allocatedKg * price : null;
    final cashValue =
        calculatedCashValue != null && calculatedCashValue.isFinite
        ? calculatedCashValue
        : null;

    return Scaffold(
      appBar: AppBar(title: const Text('مصارف وتوزيع الزكاة')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const SectionHeading(
            'توزيع المقدار المحسوب',
            subtitle: 'اختر طريقة الإخراج والجزء المراد تخصيصه',
            icon: Icons.volunteer_activism_outlined,
          ),
          const SizedBox(height: 14),
          const NoticeBox(
            text:
                'تُذكر مصارف الزكاة في سورة التوبة (٦٠). هذه الصفحة للتخطيط الشخصي ولا تعتمد مستودعاً أو جهة توزيع.',
            icon: Icons.menu_book_outlined,
            color: Color(0xFFFFF3D6),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Column(
              children: [
                _DistributionRow(
                  label: 'المحصول',
                  value: widget.record.crop,
                ),
                _DistributionRow(
                  label: 'الواجب المحسوب',
                  value: '${formatAmount(dueKg)} كجم',
                  emphasize: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const SectionHeading('طريقة الإخراج', icon: Icons.swap_horiz),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: true,
                icon: Icon(Icons.grass_outlined),
                label: Text('عيناً'),
              ),
              ButtonSegment(
                value: false,
                icon: Icon(Icons.payments_outlined),
                label: Text('قيمة نقدية'),
              ),
            ],
            selected: {_inKind},
            onSelectionChanged: (selected) =>
                setState(() => _inKind = selected.first),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'النسبة المراد تخصيصها',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Slider(
                  value: _portion,
                  min: 0,
                  max: 1,
                  divisions: 10,
                  label: '${(_portion * 100).round()}٪',
                  activeColor: hasadGreen,
                  onChanged: (value) => setState(() => _portion = value),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الجزء المخصص'),
                    Text(
                      '${(_portion * 100).round()}٪ — ${formatAmount(allocatedKg)} كجم',
                      style: const TextStyle(
                        color: hasadGreen,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (!_inKind) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _priceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'قيمة تقديرية لكل كجم (اختياري)',
                      suffixText: 'ر.س',
                      prefixIcon: Icon(Icons.price_change_outlined),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cashValue == null
                        ? 'أدخل قيمة محلية لحساب تقدير نقدي؛ لا يستخدم التطبيق سعر سوق مفترضاً.'
                        : 'القيمة التقديرية: ${formatAmount(cashValue)} ر.س',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: hasadMuted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _recipient,
            decoration: const InputDecoration(
              labelText: 'المصرف المقصود',
              prefixIcon: Icon(Icons.people_outline),
            ),
            items: _recipients
                .map(
                  (recipient) => DropdownMenuItem(
                    value: recipient,
                    child: Text(recipient),
                  ),
                )
                .toList(),
            onChanged: (value) =>
                setState(() => _recipient = value ?? _recipients.first),
          ),
          const SizedBox(height: 14),
          SurfaceCard(
            color: hasadGreenLight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ملخص التخصيص',
                  style: TextStyle(
                    color: hasadGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                _DistributionRow(
                  label: 'المصرف المختار',
                  value: _recipient,
                ),
                _DistributionRow(
                  label: 'طريقة الإخراج',
                  value: _inKind ? 'من المحصول' : 'قيمة نقدية تقديرية',
                ),
                _DistributionRow(
                  label: 'المقدار المخصص',
                  value: '${formatAmount(allocatedKg)} كجم',
                  emphasize: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PrimaryAction(
            label: 'عرض الإيصال المعلوماتي',
            icon: Icons.receipt_long_outlined,
            onPressed: widget.onOpenReceipt,
          ),
        ],
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(color: hasadMuted),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              color: emphasize ? hasadGreen : hasadInk,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}
