import 'package:flutter_test/flutter_test.dart';
import 'package:hasaad/hasad_app.dart';
import 'package:hasaad/models/farm_finance.dart';
import 'package:hasaad/models/zakat_models.dart';
import 'package:hasaad/screens/expenses_screen.dart';
import 'package:hasaad/screens/farm_management_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('calculator adds another harvest and summarizes crop totals', (
    tester,
  ) async {
    await tester.pumpWidget(const HasadApp());
    await tester.pumpAndSettle();

    expect(find.text('حاسبة زكاة المحصول'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, '400');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('إضافة سجل آخر'), findsOneWidget);
    await tester.tap(find.text('إضافة سجل آخر'));
    await tester.pumpAndSettle();
    expect(find.text('إضافة سجل جديد'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      isEmpty,
    );

    await tester.enterText(find.byType(TextField).first, '300');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    expect(find.text('إضافة سجل آخر'), findsOneWidget);
    await tester.tap(find.text('إضافة سجل آخر'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1200));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '600');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('سقي طبيعي بلا كلفة'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('سقي طبيعي بلا كلفة'));
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('محاصيلي'));
    await tester.pumpAndSettle();

    expect(find.text('إجمالي المحاصيل حسب النوع وطريقة السقي'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('700 كجم'), findsOneWidget);
    expect(find.text('600 كجم'), findsOneWidget);
    expect(find.text('35 كجم'), findsOneWidget);
    expect(find.text('0 كجم'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('عرض الإيصال المعلوماتي'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.text('عرض الإيصال المعلوماتي').first);
    await tester.pumpAndSettle();
    expect(find.text('إيصال حساب الزكاة'), findsOneWidget);
    expect(find.textContaining('غير رسمي'), findsOneWidget);
  });

  testWidgets(
    'drawer provides navigation, sharing, update, and donation rows',
    (tester) async {
      await tester.pumpWidget(const HasadApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('فتح القائمة'));
      await tester.pumpAndSettle();

      expect(find.text('الحاسبة'), findsNWidgets(2));
      expect(find.text('محاصيلي'), findsNWidgets(2));
      expect(find.text('المواسم'), findsNWidgets(2));
      expect(find.text('المصروفات'), findsNWidgets(2));
      expect(find.text('التقارير'), findsNWidgets(2));
      expect(find.text('إعدادات الحساب والمزرعة'), findsOneWidget);
      expect(find.text('مشاركة التطبيق'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('تحديث التطبيق'),
        250,
        scrollable: find.descendant(
          of: find.byType(Drawer),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('تحديث التطبيق'), findsOneWidget);
      expect(find.text('تبرع لـ شركتنا التقنية'), findsOneWidget);

      await tester.tap(find.text('تحديث التطبيق'));
      await tester.pumpAndSettle();
      expect(find.text('رابط تحديث التطبيق غير مضاف بعد.'), findsOneWidget);

      await tester.tap(find.byTooltip('فتح القائمة'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('التقارير'),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('ملخص إيرادات المحاصيل والمصروفات وصافي العائد'),
        findsOneWidget,
      );

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('المصروفات'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('سجّل مصروفاتك وتابع إجماليها'), findsOneWidget);

      await tester.tap(find.byTooltip('فتح القائمة'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعدادات الحساب والمزرعة'));
      await tester.pumpAndSettle();
      expect(find.text('إعدادات الحساب والمزرعة'), findsOneWidget);
      expect(find.text('الحساب'), findsNothing);
      expect(find.byType(NavigationBar), findsNothing);
    },
  );

  testWidgets('calculator saves a harvest price that records can edit', (
    tester,
  ) async {
    await tester.pumpWidget(const HasadApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '1000');
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('calculator-sale-price')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('calculator-sale-price')),
      '3',
    );
    await tester.scrollUntilVisible(
      find.text('إضافة سجل جديد'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('إضافة سجل جديد'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 5));

    await tester.tap(find.text('محاصيلي'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('تعديل سعر البيع'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('تعديل سعر البيع'));
    await tester.pumpAndSettle();
    expect(find.text('3 وحدة نقدية'), findsOneWidget);

    await tester.tap(find.text('تعديل سعر البيع'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('record-sale-price-field')),
      '4',
    );
    await tester.tap(find.text('حفظ السعر'));
    await tester.pumpAndSettle();

    expect(find.text('4 وحدة نقدية'), findsOneWidget);
  });

  testWidgets('farm management reports revenue and net return', (tester) async {
    final record = HarvestRecord.create(
      crop: 'قمح',
      amount: 1000,
      unit: WeightUnit.kilogram,
      irrigation: IrrigationMethod.machine,
      rules: const ZakatRules(),
      harvestedAt: DateTime(2026, 8, 15),
      salePricePerKg: 3,
    );
    final secondRecord = HarvestRecord.create(
      crop: 'قمح',
      amount: 500,
      unit: WeightUnit.kilogram,
      irrigation: IrrigationMethod.machine,
      rules: const ZakatRules(),
      harvestedAt: DateTime(2026, 8, 16),
      salePricePerKg: 2,
    );
    final expenses = [
      FarmExpense.create(
        category: FarmExpenseCategory.seeds,
        nature: FarmExpenseNature.fixed,
        amount: 250,
        description: 'بذور',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FarmManagementScreen(
            records: [record, secondRecord],
            expenses: expenses,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4000 وحدة نقدية'), findsOneWidget);
    expect(find.text('3750 وحدة نقدية'), findsOneWidget);
    expect(find.text('إضافة المصروف'), findsNothing);
    expect(find.byKey(const ValueKey('farm-expense-amount')), findsNothing);
  });

  testWidgets('expenses screen adds and deletes expenses', (tester) async {
    final expenses = <FarmExpense>[];
    late StateSetter updateHarness;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            updateHarness = setState;
            return Scaffold(
              body: ExpensesScreen(
                expenses: expenses,
                onSaveExpense: (expense) async {
                  updateHarness(() => expenses.insert(0, expense));
                },
                onDeleteExpense: (id) async {
                  updateHarness(() => expenses.removeWhere((e) => e.id == id));
                },
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('farm-expense-amount')),
      '250',
    );
    await tester.ensureVisible(find.text('إضافة المصروف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة المصروف'));
    await tester.pumpAndSettle();

    expect(expenses, hasLength(1));
    expect(expenses.single.amount, 250);
    expect(find.text('250 وحدة نقدية'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byTooltip('حذف المصروف'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('حذف المصروف'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(expenses, isEmpty);
  });
}
