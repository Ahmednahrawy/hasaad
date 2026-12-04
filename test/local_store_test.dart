  import 'package:flutter_test/flutter_test.dart';
import 'package:hasaad/models/farm_finance.dart';
import 'package:hasaad/models/zakat_models.dart';
import 'package:hasaad/services/local_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'persists harvest, settings, expenses, and per-harvest sale prices locally',
    () async {
      final store = await LocalStore.open();
      final date = DateTime(2026, 8, 15);
      final record = HarvestRecord.create(
        crop: 'قمح',
        amount: 1000,
        unit: WeightUnit.kilogram,
        irrigation: IrrigationMethod.machine,
        rules: const ZakatRules(),
        harvestedAt: date,
      );
      const settings = FarmSettings(
        ownerName: 'مزارع تجريبي',
        farmName: 'مزرعتي',
        region: 'القصيم',
        rules: ZakatRules(thresholdKg: 700),
        remindersEnabled: false,
      );
      final expense = FarmExpense.create(
        category: FarmExpenseCategory.seeds,
        nature: FarmExpenseNature.fixed,
        amount: 125,
        description: 'بذور الموسم',
        createdAt: date,
      );

      await store.saveRecord(record);
      await store.saveSettings(settings);
      await store.saveExpense(expense);
      await store.saveHarvestSalePrices({record.id: 2.5});

      final loadedRecords = await store.readRecords();
      final loadedSettings = await store.readSettings();
      final loadedExpenses = await store.readExpenses();
      final loadedSalePrices = await store.readHarvestSalePrices();

      expect(loadedRecords, hasLength(1));
      expect(loadedRecords.single.crop, 'قمح');
      expect(loadedRecords.single.calculation.dueKg, 50);
      expect(loadedSettings.farmName, 'مزرعتي');
      expect(loadedSettings.rules.thresholdKg, 700);
      expect(loadedSettings.remindersEnabled, isFalse);
      expect(loadedExpenses.single.amount, 125);
      expect(loadedExpenses.single.category, FarmExpenseCategory.seeds);
      expect(loadedSalePrices, {record.id: 2.5});

      await store.deleteExpense(expense.id);
      expect(await store.readExpenses(), isEmpty);
    },
  );

  test(
    'does not reuse old crop-level sale prices for harvest records',
    () async {
      SharedPreferences.setMockInitialValues({
        'crop_sale_prices': '{"قمح":2.5}',
      });
      final store = await LocalStore.open();

      expect(await store.readHarvestSalePrices(), isEmpty);
    },
  );
}
