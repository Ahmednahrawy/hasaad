import 'package:material_ui/material_ui.dart';

import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({
    required this.settings,
    required this.onSaveRecord,
    required this.onOpenDistribution,
    required this.onOpenReceipt,
    required this.onOpenGuide,
    super.key,
  });

  final FarmSettings settings;
  final Future<void> Function(HarvestRecord record) onSaveRecord;
  final ValueChanged<HarvestRecord> onOpenDistribution;
  final ValueChanged<HarvestRecord> onOpenReceipt;
  final VoidCallback onOpenGuide;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  static const _crops = [
    'قمح',
    'شعير',
    'أرز',
    'ذرة',
    'عدس وبقول جافة',
    'تمور',
    'زبيب',
    'زيتون',
  ];

  final _quantityController = TextEditingController();
  final _salePriceController = TextEditingController();
  String _crop = _crops.first;
  WeightUnit _unit = WeightUnit.kilogram;
  IrrigationMethod _irrigation = IrrigationMethod.machine;
  bool _savedCurrentRecord = false;

  double? get _amount => parseLocalizedNumber(_quantityController.text);
  double? get _salePrice => parseLocalizedNumber(_salePriceController.text);

  bool get _validSalePrice {
    if (_salePriceController.text.trim().isEmpty) return true;
    final price = _salePrice;
    return price != null && price.isFinite && price >= 0;
  }

  double get _safeAmount {
    final amount = _amount;
    if (amount == null ||
        !amount.isFinite ||
        amount < 0 ||
        !_unit.toKilograms(amount).isFinite) {
      return 0;
    }
    return amount;
  }

  bool get _validQuantity =>
      _amount != null &&
      _amount!.isFinite &&
      _amount! > 0 &&
      _unit.toKilograms(_amount!).isFinite;

  ZakatCalculation get _calculation => calculateZakat(
    amount: _safeAmount,
    unit: _unit,
    irrigation: _irrigation,
    rules: widget.settings.rules,
  );

  @override
  void dispose() {
    _quantityController.dispose();
    _salePriceController.dispose();
    super.dispose();
  }

  void _changeUnit(WeightUnit unit) {
    if (unit == _unit) return;
    final oldAmount = _amount;
    if (oldAmount != null && oldAmount >= 0) {
      final kilograms = _unit.toKilograms(oldAmount);
      _quantityController.text = formatAmount(
        kilograms / unit.kilogramsPerUnit,
      );
    }
    setState(() {
      _unit = unit;
      _savedCurrentRecord = false;
    });
  }

  HarvestRecord? _recordFromInput() {
    final amount = _amount;
    if (!_validQuantity || amount == null) return null;
    return HarvestRecord.create(
      crop: _crop,
      amount: amount,
      unit: _unit,
      irrigation: _irrigation,
      rules: widget.settings.rules,
      salePricePerKg: _validSalePrice ? _salePrice : null,
    );
  }

  Future<void> _save() async {
    final record = _recordFromInput();
    if (record == null) {
      _showMessage('أدخل كمية صحيحة أكبر من صفر.');
      return;
    }
    if (!_validSalePrice) {
      _showMessage('أدخل سعر بيع صحيحاً أو اتركه فارغاً.');
      return;
    }
    try {
      await widget.onSaveRecord(record);
      if (!mounted) return;
      setState(() => _savedCurrentRecord = true);
      _showMessage('تم حفظ المحصول في سجلك المحلي.');
    } catch (error) {
      if (!mounted) return;
      _showMessage('تعذر حفظ السجل: $error');
    }
  }

  void _startNewRecord() {
    setState(() {
      _quantityController.clear();
      _salePriceController.clear();
      _crop = _crops.first;
      _unit = WeightUnit.kilogram;
      _irrigation = IrrigationMethod.machine;
      _savedCurrentRecord = false;
    });
    FocusScope.of(context).unfocus();
  }

  void _openReceipt() {
    final record = _recordFromInput();
    if (record == null) {
      _showMessage('أدخل كمية صحيحة أولاً.');
      return;
    }
    widget.onOpenReceipt(record);
  }

  void _openDistribution() {
    final record = _recordFromInput();
    if (record == null) {
      _showMessage('أدخل كمية صحيحة أولاً.');
      return;
    }
    widget.onOpenDistribution(record);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final calculation = _calculation;
    final validQuantity = _validQuantity;
    final dueText = calculation.meetsThreshold
        ? '${formatAmount(calculation.dueKg)} كجم'
        : 'لا تجب حسب النصاب المستخدم';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionHeading(
          'حاسبة زكاة المحصول',
          subtitle: 'أدخل البيانات لعرض تقدير واضح للمقدار',
          icon: Icons.eco_outlined,
        ),
        const SizedBox(height: 14),
        SurfaceCard(
          color: hasadGreen,
          borderColor: hasadGreen,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.balance, color: Color(0xFFFFDEA3)),
                  const SizedBox(width: 8),
                  Text(
                    'النصاب المرجعي ${formatAmount(widget.settings.rules.thresholdKg)} كجم',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                '﴿ وَآتُوا حَقَّهُ يَوْمَ حَصَادِهِ ﴾',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFFFDEA3),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'الأنعام • ١٤١',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.white70),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _StepTitle(number: '١', title: 'نوع المحصول الزراعي'),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _crop,
          decoration: const InputDecoration(
            labelText: 'المحصول',
            prefixIcon: Icon(Icons.grass_outlined),
          ),
          items: _crops
              .map((crop) => DropdownMenuItem(value: crop, child: Text(crop)))
              .toList(),
          onChanged: (value) => setState(() {
            if (value != null && value != _crop) {
              _crop = value;
              _salePriceController.clear();
            }
            _savedCurrentRecord = false;
          }),
        ),
        const SizedBox(height: 16),
        _StepTitle(number: '٢', title: 'كمية المحصول'),
        const SizedBox(height: 8),
        SurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SegmentedButton<WeightUnit>(
                segments: const [
                  ButtonSegment(
                    value: WeightUnit.kilogram,
                    label: Text('كيلوجرام'),
                  ),
                  ButtonSegment(value: WeightUnit.wasq, label: Text('أوسق')),
                ],
                selected: {_unit},
                onSelectionChanged: (selected) => _changeUnit(selected.first),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.right,
                decoration: InputDecoration(
                  labelText: 'إجمالي وزن المحصول',
                  hintText: 'مثال: 1850',
                  suffixText: _unit.label,
                  errorText: _quantityController.text.isEmpty ||
                          _amount != null && _amount! >= 0
                      ? null
                      : 'أدخل رقماً صحيحاً موجباً',
                ),
                onChanged: (_) => setState(() {
                  _savedCurrentRecord = false;
                }),
              ),
              const SizedBox(height: 10),
              NoticeBox(
                icon: Icons.info_outline,
                text:
                    'التحويل التقريبي المستخدم: ١ وسق = ١٣٠٫٦ كجم. تختلف أوزان المحاصيل بحسب النوع والرطوبة.',
              ),
              const SizedBox(height: 12),
              _ProgressIndicator(
                totalKg: calculation.totalKg,
                thresholdKg: calculation.thresholdKg,
                meetsThreshold: calculation.meetsThreshold,
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _StepTitle(number: '٣', title: 'سعر البيع لهذا السجل (اختياري)'),
        const SizedBox(height: 8),
        SurfaceCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                key: const ValueKey('calculator-sale-price'),
                controller: _salePriceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: 'سعر البيع لكل كجم',
                  suffixText: 'وحدة نقدية',
                  prefixIcon: const Icon(Icons.sell_outlined),
                  errorText: _validSalePrice
                      ? null
                      : 'أدخل سعراً صحيحاً غير سالب',
                  helperText:
                      'يُحفظ مع هذا السجل ويمكن تعديله من صفحة محاصيلي.',
                ),
                onChanged: (_) => setState(() {
                  _savedCurrentRecord = false;
                }),
              ),
              if (_validQuantity && _validSalePrice && _salePrice != null) ...[
                const SizedBox(height: 8),
                _SummaryRow(
                  label: 'قيمة البيع التقديرية لهذا السجل',
                  value:
                      '${formatAmount(_calculation.totalKg * _salePrice!)} وحدة نقدية',
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        _StepTitle(number: '٤', title: 'وسيلة وطريقة السقي'),
        const SizedBox(height: 8),
        ...IrrigationMethod.values.map(
          (method) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _IrrigationOption(
              method: method,
              rate: widget.settings.rules.rateFor(method),
              selected: method == _irrigation,
              onTap: () => setState(() {
                _irrigation = method;
                _savedCurrentRecord = false;
              }),
            ),
          ),
        ),
        const SizedBox(height: 10),
        _StepTitle(number: '٥', title: 'النتيجة التقديرية'),
        const SizedBox(height: 8),
        SurfaceCard(
          borderColor: hasadGold,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3D6),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    child: Text(
                      calculation.meetsThreshold
                          ? 'المقدار المحسوب'
                          : 'دون النصاب المرجعي',
                      style: const TextStyle(
                        color: hasadGreenDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Column(
                  children: [
                    Text(
                      dueText,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: hasadGreen,
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'النسبة المرجعية ${formatAmount(calculation.rate * 100)}٪',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: hasadMuted),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              _SummaryRow(
                label: 'إجمالي المحصول بعد التحويل',
                value: '${formatAmount(calculation.totalKg)} كجم',
              ),
              _SummaryRow(
                label: 'حد النصاب المرجعي',
                value: '${formatAmount(calculation.thresholdKg)} كجم',
              ),
              _SummaryRow(
                label: 'طريقة السقي',
                value: _irrigation.shortLabel,
              ),
              _SummaryRow(
                label: 'الزكاة التقديرية',
                value: '${formatAmount(calculation.dueKg)} كجم',
                emphasize: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const NoticeBox(
          text:
              'قيم النصاب ونسب السقي أعلاه افتراضات مرجعية قابلة للتعديل وليست فتوى أو حكماً رسمياً. راجع جهة علمية موثوقة لحالتك.',
          icon: Icons.gavel_outlined,
          color: Color(0xFFFFF3D6),
        ),
        const SizedBox(height: 14),
        PrimaryAction(
          label: _savedCurrentRecord ? 'إضافة سجل آخر' : 'إضافة سجل جديد',
          icon: _savedCurrentRecord ? Icons.add : Icons.save,
          onPressed: _savedCurrentRecord
              ? _startNewRecord
              : validQuantity
              ? _save
              : null,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: validQuantity ? _openReceipt : null,
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: const Text('إيصال PDF'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: validQuantity ? _openDistribution : null,
                icon: const Icon(Icons.volunteer_activism_outlined),
                label: const Text('توزيع الزكاة'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: widget.onOpenGuide,
          icon: const Icon(Icons.menu_book_outlined),
          label: const Text('اقرأ دليل النصاب والأحكام'),
        ),
      ],
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 13,
        backgroundColor: hasadGreen,
        child: Text(
          number,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
}

class _ProgressIndicator extends StatelessWidget {
  const _ProgressIndicator({
    required this.totalKg,
    required this.thresholdKg,
    required this.meetsThreshold,
  });

  final double totalKg;
  final double thresholdKg;
  final bool meetsThreshold;

  @override
  Widget build(BuildContext context) {
    final progress = (totalKg / thresholdKg).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              meetsThreshold ? Icons.verified_outlined : Icons.info_outline,
              size: 18,
              color: meetsThreshold ? hasadGreen : hasadMuted,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                meetsThreshold
                    ? 'بلغ المقدار النصاب المستخدم'
                    : 'لم يبلغ النصاب المستخدم بعد',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: hasadGreenLight,
            color: hasadGreen,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'المسجل ${formatAmount(totalKg)} كجم من ${formatAmount(thresholdKg)} كجم',
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: hasadMuted),
        ),
      ],
    );
  }
}

class _IrrigationOption extends StatelessWidget {
  const _IrrigationOption({
    required this.method,
    required this.rate,
    required this.selected,
    required this.onTap,
  });

  final IrrigationMethod method;
  final double rate;
  final bool selected;
  final VoidCallback onTap;

  IconData get _icon => switch (method) {
    IrrigationMethod.rainFed => Icons.cloud_outlined,
    IrrigationMethod.machine => Icons.water_outlined,
    IrrigationMethod.mixed => Icons.tune,
  };

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? hasadGreenLight : Colors.white,
    borderRadius: BorderRadius.circular(13),
    child: InkWell(
      borderRadius: BorderRadius.circular(13),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: selected ? hasadGreen : hasadBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(_icon, color: hasadGreen),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    method.label,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'نسبة مرجعية ${formatAmount(rate * 100)}٪',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: hasadMuted),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(Icons.check_circle, color: hasadGreen)
            else
              Text(
                '${formatAmount(rate * 100)}٪',
                style: const TextStyle(
                  color: hasadGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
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
            style: TextStyle(
              color: emphasize ? hasadGreen : hasadMuted,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.normal,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: hasadInk,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
