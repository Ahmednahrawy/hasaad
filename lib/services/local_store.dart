import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/zakat_models.dart';

class LocalStore {
  LocalStore(this._preferences);

  static const _recordsKey = 'harvest_records';
  static const _settingsKey = 'farm_settings';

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
}
