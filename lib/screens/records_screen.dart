 import 'package:material_ui/material_ui.dart';

import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({
    required this.records,
    required this.onDelete,
    required this.onSaveRecord,
    required this.onOpenReceipt,
    super.key,
  });

  final List<HarvestRecord> records;
  final Future<void> Function(String id) onDelete;
  final Future<void> Function(HarvestRecord record) onSaveRecord;
  final ValueChanged<HarvestRecord> onOpenReceipt;

  Future<void> _confirmDelete(
    BuildContext context,
    HarvestRecord record,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف السجل؟'),
        content: Text('سيُحذف سجل ${record.crop} من هذا الجهاز.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await onDelete(record.id);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر حذف السجل: $error')));
    }
  }

  Future<void> _editSalePrice(
    BuildContext context,
    HarvestRecord record,
  ) async {
    final salePrice = await showDialog<double>(
      context: context,
      builder: (dialogContext) => _SalePriceDialog(
        crop: record.crop,
        initialPrice: record.salePricePerKg,
      ),
    );
    if (salePrice == null) return;
    try {
      await onSaveRecord(record.withSalePricePerKg(salePrice));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('تعذر حفظ سعر البيع: $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final recordsByCropAndIrrigation =
        <({String crop, IrrigationMethod irrigation}), List<HarvestRecord>>{};
    for (final record in records) {
      recordsByCropAndIrrigation
          .putIfAbsent((
            crop: record.crop,
            irrigation: record.irrigation,
          ), () => [])
          .add(record);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionHeading(
          'سجل محاصيلي والمواسم',
          subtitle: 'محفوظ على هذا الجهاز فقط',
          icon: Icons.agriculture_outlined,
        ),
        const SizedBox(height: 14),
        SurfaceCard(
          color: hasadGreen,
          borderColor: hasadGreen,
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0x33FFFFFF),
                child: Icon(Icons.inventory_2_outlined, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'إجمالي السجلات المحفوظة',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.white),
                ),
              ),
              Text(
                '${records.length}',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        if (recordsByCropAndIrrigation.isNotEmpty) ...[
          const SizedBox(height: 14),
          _CropTotalsCard(
            recordsByCropAndIrrigation: recordsByCropAndIrrigation,
          ),
        ],
        const SizedBox(height: 14),
        if (records.isEmpty)
          const SurfaceCard(
            child: Column(
              children: [
                Icon(Icons.spa_outlined, color: hasadGreen, size: 38),
                SizedBox(height: 8),
                Text(
                  'لا توجد محاصيل مسجلة بعد',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'أجرِ حساباً واحفظه ليظهر هنا.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
        else
          ...records.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RecordCard(
                record: record,
                onEditSalePrice: () => _editSalePrice(context, record),
                onOpenReceipt: () => onOpenReceipt(record),
                onDelete: () => _confirmDelete(context, record),
              ),
            ),
          ),
        const SizedBox(height: 10),
        const NoticeBox(
          text: 'السجلات للاستخدام الشخصي ولا تتم مزامنتها أو إرسالها إلى جهة خارجية.',
          icon: Icons.lock_outline,
        ),
      ],
    );
  }
}

class _CropTotalsCard extends StatelessWidget {
  const _CropTotalsCard({required this.recordsByCropAndIrrigation});

  final Map<({String crop, IrrigationMethod irrigation}), List<HarvestRecord>>
  recordsByCropAndIrrigation;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.dashboard_outlined, color: hasadGreen),
            const SizedBox(width: 8),
            Text(
              'إجمالي المحاصيل حسب النوع وطريقة السقي',
              style: Theme.of(context).textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...recordsByCropAndIrrigation.entries.indexed.map((indexedEntry) {
          final index = indexedEntry.$1;
          final entry = indexedEntry.$2;
          final totalKg = entry.value.fold<double>(
            0,
            (sum, record) => sum + record.calculation.totalKg,
          );
          final referenceRecord = entry.value.reduce(
            (first, second) =>
                first.harvestedAt.isAfter(second.harvestedAt) ? first : second,
          );
          final rules = ZakatRules(
            thresholdKg: referenceRecord.calculation.thresholdKg,
            rainFedRate: referenceRecord.calculation.rate,
            machineRate: referenceRecord.calculation.rate,
            mixedRate: referenceRecord.calculation.rate,
          );
          final calculation = calculateZakat(
            amount: totalKg,
            unit: WeightUnit.kilogram,
            irrigation: entry.key.irrigation,
            rules: rules,
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        entry.key.crop,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(entry.key.irrigation.shortLabel),
                  ],
                ),
                _RecordLine(
                  label: 'عدد السجلات',
                  value: '${entry.value.length}',
                ),
                _RecordLine(
                  label: 'إجمالي الوزن',
                  value: '${formatAmount(totalKg)} كجم',
                ),
                _RecordLine(
                  label: 'النصاب المستخدم',
                  value: '${formatAmount(calculation.thresholdKg)} كجم',
                ),
                _RecordLine(
                  label: 'الزكاة التقديرية',
                  value: '${formatAmount(calculation.dueKg)} كجم',
                  emphasize: true,
                ),
                if (index < recordsByCropAndIrrigation.length - 1)
                  const Divider(height: 18),
              ],
            ),
          );
        }),
      ],
    ),
  );
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.record,
    required this.onEditSalePrice,
    required this.onOpenReceipt,
    required this.onDelete,
  });

  final HarvestRecord record;
  final VoidCallback onEditSalePrice;
  final VoidCallback onOpenReceipt;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.grass, color: hasadGreen),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                record.crop,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            IconButton(
              onPressed: onDelete,
              tooltip: 'حذف السجل',
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        Text(
          formatDate(record.harvestedAt),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: hasadMuted),
        ),
        const Divider(height: 20),
        _RecordLine(
          label: 'الكمية',
          value: '${formatAmount(record.calculation.totalKg)} كجم',
        ),
        _RecordLine(label: 'السقي', value: record.irrigation.shortLabel),
        _RecordLine(
          label: 'سعر البيع لكل كجم',
          value: record.salePricePerKg == null
              ? 'غير محدد'
              : '${formatAmount(record.salePricePerKg!)} وحدة نقدية',
        ),
        _RecordLine(
          label: 'المقدار المحسوب',
          value: '${formatAmount(record.calculation.dueKg)} كجم',
          emphasize: true,
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onEditSalePrice,
          icon: const Icon(Icons.edit_outlined),
          label: Text(
            record.salePricePerKg == null
                ? 'إضافة سعر البيع'
                : 'تعديل سعر البيع',
          ),
        ),
        OutlinedButton.icon(
          onPressed: onOpenReceipt,
          icon: const Icon(Icons.receipt_long_outlined),
          label: const Text('عرض الإيصال المعلوماتي'),
        ),
      ],
    ),
  );
}

class _RecordLine extends StatelessWidget {
  const _RecordLine({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: const TextStyle(color: hasadMuted)),
        ),
        Text(
          value,
          style: TextStyle(
            color: emphasize ? hasadGreen : hasadInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _SalePriceDialog extends StatefulWidget {
  const _SalePriceDialog({required this.crop, required this.initialPrice});

  final String crop;
  final double? initialPrice;

  @override
  State<_SalePriceDialog> createState() => _SalePriceDialogState();
}

class _SalePriceDialogState extends State<_SalePriceDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialPrice == null ? '' : formatAmount(widget.initialPrice!),
  );
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final price = parseLocalizedNumber(_controller.text);
    if (price == null || !price.isFinite || price < 0) {
      setState(() => _errorText = 'أدخل سعراً صحيحاً غير سالب.');
      return;
    }
    Navigator.pop(context, price);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text('سعر البيع لمحصول ${widget.crop}'),
    content: TextField(
      key: const ValueKey('record-sale-price-field'),
      controller: _controller,
      autofocus: true,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: 'سعر البيع لكل كجم',
        suffixText: 'وحدة نقدية',
        errorText: _errorText,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('إلغاء'),
      ),
      FilledButton(onPressed: _save, child: const Text('حفظ السعر')),
    ],
  );
}
