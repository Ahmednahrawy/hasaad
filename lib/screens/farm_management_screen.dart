import 'package:material_ui/material_ui.dart';

import '../models/farm_finance.dart';
import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class FarmManagementScreen extends StatefulWidget {
  const FarmManagementScreen({
    required this.records,
    required this.expenses,
    required this.salePrices,
    required this.onSaveExpense,
    required this.onDeleteExpense,
    required this.onSaveSalePrices,
    super.key,
  });

  final List<HarvestRecord> records;
  final List<FarmExpense> expenses;
  final Map<String, double> salePrices;
  final Future<void> Function(FarmExpense expense) onSaveExpense;
  final Future<void> Function(String id) onDeleteExpense;
  final Future<void> Function(Map<String, double> salePrices)
  onSaveSalePrices;

  @override
  State<FarmManagementScreen> createState() => _FarmManagementScreenState();
}

class _FarmManagementScreenState extends State<FarmManagementScreen> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final Map<String, double> _salePrices;
  FarmExpenseCategory _category = FarmExpenseCategory.labor;
  FarmExpenseNature _nature = FarmExpenseNature.fixed;
  bool _savingExpense = false;
  bool _savingSalePrices = false;

  @override
  void initState() {
    super.initState();
    _salePrices = Map<String, double>.of(widget.salePrices);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  double get _totalRevenue => widget.records.fold<double>(
    0,
    (total, record) =>
        total +
        record.calculation.totalKg * (_salePrices[record.id] ?? 0),
  );

  double get _totalExpenses => widget.expenses.fold<double>(
    0,
    (total, expense) => total + expense.amount,
  );

  double get _fixedExpenses => widget.expenses
      .where((expense) => expense.nature == FarmExpenseNature.fixed)
      .fold<double>(0, (total, expense) => total + expense.amount);

  double get _otherExpenses => _totalExpenses - _fixedExpenses;

  void _updateSalePrice(String recordId, String value) {
    final parsed = parseLocalizedNumber(value);
    setState(() {
      if (value.trim().isEmpty ||
          parsed == null ||
          !parsed.isFinite ||
          parsed < 0) {
        _salePrices.remove(recordId);
      } else {
        _salePrices[recordId] = parsed;
      }
    });
  }

  Future<void> _saveSalePrices() async {
    setState(() => _savingSalePrices = true);
    try {
      await widget.onSaveSalePrices(Map<String, double>.of(_salePrices));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ أسعار البيع محلياً.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ أسعار البيع: $error')),
      );
    } finally {
      if (mounted) setState(() => _savingSalePrices = false);
    }
  }

  Future<void> _addExpense() async {
    final amount = parseLocalizedNumber(_amountController.text);
    if (amount == null || !amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أدخل مبلغاً صحيحاً أكبر من صفر.')),
      );
      return;
    }

    final expense = FarmExpense.create(
      category: _category,
      nature: _nature,
      amount: amount,
      description: _descriptionController.text,
    );
    setState(() => _savingExpense = true);
    try {
      await widget.onSaveExpense(expense);
      if (!mounted) return;
      _amountController.clear();
      _descriptionController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تمت إضافة المصروف.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذرت إضافة المصروف: $error')),
      );
    } finally {
      if (mounted) setState(() => _savingExpense = false);
    }
  }

  Future<void> _deleteExpense(FarmExpense expense) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف المصروف؟'),
        content: Text('سيُحذف مصروف ${expense.category.label}.'),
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
      await widget.onDeleteExpense(expense.id);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حذف المصروف: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        const SectionHeading(
          'إدارة المزرعة',
          subtitle: 'متابعة المصروفات والإيرادات وصافي العائد',
          icon: Icons.agriculture_outlined,
        ),
        const SizedBox(height: 14),
        _revenueCard(widget.records),
        const SizedBox(height: 12),
        SurfaceCard(
          color: hasadGreen,
          borderColor: hasadGreen,
          child: Column(
            children: [
              _FinanceMetric(
                label: 'إجمالي الإيرادات',
                value: _money(_totalRevenue),
                color: Colors.white,
              ),
              const Divider(color: Color(0x55FFFFFF), height: 20),
              _FinanceMetric(
                label: 'إجمالي المصروفات',
                value: _money(_totalExpenses),
                color: Colors.white,
              ),
              const Divider(color: Color(0x55FFFFFF), height: 20),
              _FinanceMetric(
                label: 'صافي عائد الحصاد',
                value: _money(_totalRevenue - _totalExpenses),
                color: Colors.white,
                emphasize: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _expenseForm(),
        const SizedBox(height: 14),
        SurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                'ملخص المصروفات',
                icon: Icons.receipt_long_outlined,
              ),
              const SizedBox(height: 10),
              _FinanceMetric(
                label: 'المصروفات الثابتة',
                value: _money(_fixedExpenses),
              ),
              _FinanceMetric(
                label: 'المصروفات الأخرى',
                value: _money(_otherExpenses),
              ),
              const SizedBox(height: 8),
              if (widget.expenses.isEmpty)
                const Text('لم تُضف مصروفات بعد.')
              else
                ...widget.expenses.map(_expenseTile),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const NoticeBox(
          text:
              'تُحفظ البيانات على هذا الجهاز فقط. استخدم العملة نفسها لكل الأسعار والمصروفات. المصروف الثابت يُسجل مرة واحدة عند إضافته ولا يتكرر تلقائياً.',
          icon: Icons.lock_outline,
        ),
      ],
    );
  }

  Widget _revenueCard(List<HarvestRecord> records) => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          'الإيرادات حسب سجل الحصاد',
          subtitle: 'أدخل سعر كل سجل على حدة لمراعاة تغيّر الأسعار',
          icon: Icons.trending_up,
        ),
        const SizedBox(height: 12),
        if (records.isEmpty)
          const NoticeBox(
            text: 'احفظ سجلات المحاصيل أولاً حتى تتمكن من تقدير الإيرادات.',
            icon: Icons.info_outline,
          )
        else ...[
          ...records.map(
            (record) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              record.crop,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${formatAmount(record.calculation.totalKg)} كجم · ${formatDate(record.harvestedAt)}',
                              style: Theme.of(
                                context,
                              ).textTheme.bodySmall?.copyWith(
                                color: hasadMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 168,
                        child: TextFormField(
                          key: ValueKey('sale-price-${record.id}'),
                          initialValue: _salePrices[record.id] == null
                              ? ''
                              : formatAmount(_salePrices[record.id]!),
                          onChanged: (value) =>
                              _updateSalePrice(record.id, value),
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'سعر البيع لكل كجم',
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      'إيراد هذا السجل: ${_money(record.calculation.totalKg * (_salePrices[record.id] ?? 0))}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: hasadGreen,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          PrimaryAction(
            label: _savingSalePrices ? 'جارٍ الحفظ…' : 'حفظ أسعار البيع',
            icon: Icons.save_outlined,
            onPressed: _savingSalePrices ? null : _saveSalePrices,
          ),
        ],
      ],
    ),
  );

  Widget _expenseForm() => SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(
          'إضافة مصروف',
          subtitle: 'أضف المصروف عند حدوثه، دون ربطه بحصاد معين',
          icon: Icons.add_card,
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<FarmExpenseCategory>(
          initialValue: _category,
          decoration: const InputDecoration(labelText: 'نوع المصروف'),
          items: FarmExpenseCategory.values
              .map(
                (category) => DropdownMenuItem(
                  value: category,
                  child: Text(category.label),
                ),
              )
              .toList(),
          onChanged: (category) {
            if (category != null) setState(() => _category = category);
          },
        ),
        const SizedBox(height: 10),
        SegmentedButton<FarmExpenseNature>(
          segments: FarmExpenseNature.values
              .map(
                (nature) => ButtonSegment(
                  value: nature,
                  label: Text(nature.label),
                ),
              )
              .toList(),
          selected: {_nature},
          onSelectionChanged: (selection) =>
              setState(() => _nature = selection.first),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _descriptionController,
          decoration: const InputDecoration(
            labelText: 'وصف أو ملاحظة (اختياري)',
            prefixIcon: Icon(Icons.notes_outlined),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('farm-expense-amount'),
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'المبلغ (وحدة نقدية)',
            prefixIcon: Icon(Icons.payments_outlined),
          ),
        ),
        const SizedBox(height: 12),
        PrimaryAction(
          label: _savingExpense ? 'جارٍ الإضافة…' : 'إضافة المصروف',
          icon: Icons.add,
          onPressed: _savingExpense ? null : _addExpense,
        ),
      ],
    ),
  );

  Widget _expenseTile(FarmExpense expense) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: CircleAvatar(
      backgroundColor: hasadGreenLight,
      child: Icon(_expenseIcon(expense.category), color: hasadGreen),
    ),
    title: Text(
      expense.description.isEmpty
          ? expense.category.label
          : expense.description,
      style: const TextStyle(fontWeight: FontWeight.w600),
    ),
    subtitle: Text(
      '${expense.category.label} · ${expense.nature.label} · ${formatDate(expense.createdAt)}',
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(_money(expense.amount)),
        IconButton(
          tooltip: 'حذف المصروف',
          onPressed: () => _deleteExpense(expense),
          icon: const Icon(Icons.delete_outline),
        ),
      ],
    ),
  );

  IconData _expenseIcon(FarmExpenseCategory category) => switch (category) {
    FarmExpenseCategory.labor => Icons.people_outline,
    FarmExpenseCategory.seeds => Icons.grass,
    FarmExpenseCategory.fertilizer => Icons.compost_outlined,
    FarmExpenseCategory.irrigation => Icons.water_drop_outlined,
    FarmExpenseCategory.transport => Icons.local_shipping_outlined,
    FarmExpenseCategory.other => Icons.more_horiz,
  };

  String _money(double amount) => '${formatAmount(amount)} وحدة نقدية';
}

class _FinanceMetric extends StatelessWidget {
  const _FinanceMetric({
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
