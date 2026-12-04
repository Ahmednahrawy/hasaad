import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/farm_finance.dart';
import '../models/zakat_models.dart';

class LocalStore {
  LocalStore(this._preferences);

  static const _recordsKey = 'harvest_records';
  static const _settingsKey = 'farm_settings';
  static const _expensesKey = 'farm_expenses';
  static const _harvestSalePricesKey = 'harvest_sale_prices_by_record';

  final SharedPreferences _preferences;

  static Future<LocalStore> open() async =>
      LocalStore(await SharedPreferences.getInstance());

  Future<List<HarvestRecord>> readRecords() async {
    final raw = _preferences.getString(_recordsKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    final records = decoded
        .map(
          (entry) => HarvestRecord.fromJson(entry as Map<String, dynamic>),
        )
        .toList();
    records.sort((a, b) => b.harvestedAt.compareTo(a.harvestedAt));
    return records;
  }

  Future<void> saveRecord(HarvestRecord record) async {
    final records = await readRecords();
    records.removeWhere((existing) => existing.id == record.id);
    records.insert(0, record);
    await _preferences.setString(_recordsKey, encodeRecords(records));
  }

  Future<void> deleteRecord(String id) async {
    final records = await readRecords();
    records.removeWhere((record) => record.id == id);
    await _preferences.setString(_recordsKey, encodeRecords(records));
  }

  Future<FarmSettings> readSettings() async {
    final raw = _preferences.getString(_settingsKey);
    if (raw == null) return const FarmSettings();
    return FarmSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> saveSettings(FarmSettings settings) async {
    await _preferences.setString(_settingsKey, jsonEncode(settings.toJson()));
  }

  Future<List<FarmExpense>> readExpenses() async {
    final raw = _preferences.getString(_expensesKey);
    if (raw == null) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    final expenses = decoded
        .map((entry) => FarmExpense.fromJson(entry as Map<String, dynamic>))
        .toList();
    expenses.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return expenses;
  }

  Future<void> saveExpense(FarmExpense expense) async {
    final expenses = await readExpenses();
    expenses.removeWhere((existing) => existing.id == expense.id);
    expenses.insert(0, expense);
    await _preferences.setString(_expensesKey, encodeFarmExpenses(expenses));
  }

  Future<void> deleteExpense(String id) async {
    final expenses = await readExpenses();
    expenses.removeWhere((expense) => expense.id == id);
    await _preferences.setString(_expensesKey, encodeFarmExpenses(expenses));
  }

  Future<Map<String, double>> readHarvestSalePrices() async {
    final raw = _preferences.getString(_harvestSalePricesKey);
    if (raw == null) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (recordId, amount) => MapEntry(recordId, (amount as num).toDouble()),
    );
  }

  Future<void> saveHarvestSalePrices(Map<String, double> salePrices) async {
    await _preferences.setString(
      _harvestSalePricesKey,
      jsonEncode(salePrices),
    );
  }

  Future<void> clearHarvestSalePrices() async {
    await _preferences.remove(_harvestSalePricesKey);
  }
}
