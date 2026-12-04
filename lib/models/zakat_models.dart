import 'dart:convert';

enum WeightUnit { kilogram, wasq }

extension WeightUnitLabel on WeightUnit {
  String get label => switch (this) {
    WeightUnit.kilogram => 'كجم',
    WeightUnit.wasq => 'وسق',
  };

  double get kilogramsPerUnit => switch (this) {
    WeightUnit.kilogram => 1,
    WeightUnit.wasq => 130.6,
  };

  double toKilograms(double amount) => amount * kilogramsPerUnit;
}

enum IrrigationMethod { rainFed, machine, mixed }

extension IrrigationMethodLabel on IrrigationMethod {
  String get label => switch (this) {
    IrrigationMethod.rainFed => 'سقي طبيعي بلا كلفة',
    IrrigationMethod.machine => 'سقي بآلات ومؤونة',
    IrrigationMethod.mixed => 'سقي مشترك',
  };

  String get shortLabel => switch (this) {
    IrrigationMethod.rainFed => 'بلا كلفة',
    IrrigationMethod.machine => 'بكلفة',
    IrrigationMethod.mixed => 'مشترك',
  };
}

class ZakatRules {
  const ZakatRules({
    this.thresholdKg = 653,
    this.rainFedRate = 0.10,
    this.machineRate = 0.05,
    this.mixedRate = 0.075,
  });

  final double thresholdKg;
  final double rainFedRate;
  final double machineRate;
  final double mixedRate;

  double rateFor(IrrigationMethod method) => switch (method) {
    IrrigationMethod.rainFed => rainFedRate,
    IrrigationMethod.machine => machineRate,
    IrrigationMethod.mixed => mixedRate,
  };

  Map<String, Object> toJson() => {
    'thresholdKg': thresholdKg,
    'rainFedRate': rainFedRate,
    'machineRate': machineRate,
    'mixedRate': mixedRate,
  };

  factory ZakatRules.fromJson(Map<String, dynamic> json) => ZakatRules(
    thresholdKg: (json['thresholdKg'] as num?)?.toDouble() ?? 653,
    rainFedRate: (json['rainFedRate'] as num?)?.toDouble() ?? 0.10,
    machineRate: (json['machineRate'] as num?)?.toDouble() ?? 0.05,
    mixedRate: (json['mixedRate'] as num?)?.toDouble() ?? 0.075,
  );
}

class ZakatCalculation {
  const ZakatCalculation({
    required this.totalKg,
    required this.thresholdKg,
    required this.rate,
    required this.dueKg,
  });

  final double totalKg;
  final double thresholdKg;
  final double rate;
  final double dueKg;

  bool get meetsThreshold => totalKg >= thresholdKg;
}

ZakatCalculation calculateZakat({
  required double amount,
  required WeightUnit unit,
  required IrrigationMethod irrigation,
  ZakatRules rules = const ZakatRules(),
}) {
  if (!amount.isFinite || amount < 0) {
    throw ArgumentError.value(amount, 'amount', 'Must be a finite, non-negative value.');
  }
  if (!rules.thresholdKg.isFinite || rules.thresholdKg <= 0) {
    throw ArgumentError.value(
      rules.thresholdKg,
      'thresholdKg',
      'Must be a finite, positive value.',
    );
  }
  final rate = rules.rateFor(irrigation);
  if (!rate.isFinite || rate < 0 || rate > 1) {
    throw ArgumentError.value(rate, 'rate', 'Must be between 0 and 1.');
  }

  final totalKg = unit.toKilograms(amount);
  if (!totalKg.isFinite) {
    throw ArgumentError.value(amount, 'amount', 'Converted weight is too large.');
  }
  final meetsThreshold = totalKg >= rules.thresholdKg;
  return ZakatCalculation(
    totalKg: totalKg,
    thresholdKg: rules.thresholdKg,
    rate: rate,
    dueKg: meetsThreshold ? totalKg * rate : 0,
  );
}

class FarmSettings {
  const FarmSettings({
    this.ownerName = '',
    this.farmName = '',
    this.region = '',
    this.rules = const ZakatRules(),
    this.remindersEnabled = true,
    this.enabledReminderIds = const [],
  });

  final String ownerName;
  final String farmName;
  final String region;
  final ZakatRules rules;
  final bool remindersEnabled;
  final List<String> enabledReminderIds;

  FarmSettings copyWith({
    String? ownerName,
    String? farmName,
    String? region,
    ZakatRules? rules,
    bool? remindersEnabled,
    List<String>? enabledReminderIds,
  }) => FarmSettings(
    ownerName: ownerName ?? this.ownerName,
    farmName: farmName ?? this.farmName,
    region: region ?? this.region,
    rules: rules ?? this.rules,
    remindersEnabled: remindersEnabled ?? this.remindersEnabled,
    enabledReminderIds: enabledReminderIds ?? this.enabledReminderIds,
  );

  Map<String, Object> toJson() => {
    'ownerName': ownerName,
    'farmName': farmName,
    'region': region,
    'rules': rules.toJson(),
    'remindersEnabled': remindersEnabled,
    'enabledReminderIds': enabledReminderIds,
  };

  factory FarmSettings.fromJson(Map<String, dynamic> json) {
    final rulesJson = json['rules'];
    return FarmSettings(
      ownerName: json['ownerName'] as String? ?? '',
      farmName: json['farmName'] as String? ?? '',
      region: json['region'] as String? ?? '',
      rules: rulesJson is Map<String, dynamic>
          ? ZakatRules.fromJson(rulesJson)
          : const ZakatRules(),
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
      enabledReminderIds:
          (json['enabledReminderIds'] as List<dynamic>?)?.cast<String>() ??
          const [],
    );
  }
}

class HarvestRecord {
  const HarvestRecord({
    required this.id,
    required this.crop,
    required this.amount,
    required this.unit,
    required this.irrigation,
    required this.calculation,
    required this.harvestedAt,
    this.salePricePerKg,
  });

  final String id;
  final String crop;
  final double amount;
  final WeightUnit unit;
  final IrrigationMethod irrigation;
  final ZakatCalculation calculation;
  final DateTime harvestedAt;
  final double? salePricePerKg;

  HarvestRecord withSalePricePerKg(double? salePrice) {
    _validateSalePrice(salePrice);
    return HarvestRecord(
      id: id,
      crop: crop,
      amount: amount,
      unit: unit,
      irrigation: irrigation,
      calculation: calculation,
      harvestedAt: harvestedAt,
      salePricePerKg: salePrice,
    );
  }

  factory HarvestRecord.create({
    required String crop,
    required double amount,
    required WeightUnit unit,
    required IrrigationMethod irrigation,
    required ZakatRules rules,
    DateTime? harvestedAt,
    double? salePricePerKg,
  }) {
    _validateSalePrice(salePricePerKg);
    final date = harvestedAt ?? DateTime.now();
    return HarvestRecord(
      id: date.microsecondsSinceEpoch.toString(),
      crop: crop,
      amount: amount,
      unit: unit,
      irrigation: irrigation,
      calculation: calculateZakat(
        amount: amount,
        unit: unit,
        irrigation: irrigation,
        rules: rules,
      ),
      harvestedAt: date,
      salePricePerKg: salePricePerKg,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'crop': crop,
    'amount': amount,
    'unit': unit.name,
    'irrigation': irrigation.name,
    'totalKg': calculation.totalKg,
    'thresholdKg': calculation.thresholdKg,
    'rate': calculation.rate,
    'dueKg': calculation.dueKg,
    'harvestedAt': harvestedAt.toIso8601String(),
    'salePricePerKg': salePricePerKg,
  };

  factory HarvestRecord.fromJson(Map<String, dynamic> json) {
    final calculation = ZakatCalculation(
      totalKg: (json['totalKg'] as num).toDouble(),
      thresholdKg: (json['thresholdKg'] as num).toDouble(),
      rate: (json['rate'] as num).toDouble(),
      dueKg: (json['dueKg'] as num).toDouble(),
    );
    return HarvestRecord(
      id: json['id'] as String,
      crop: json['crop'] as String,
      amount: (json['amount'] as num).toDouble(),
      unit: WeightUnit.values.byName(json['unit'] as String),
      irrigation: IrrigationMethod.values.byName(json['irrigation'] as String),
      calculation: calculation,
      harvestedAt: DateTime.parse(json['harvestedAt'] as String),
      salePricePerKg: (json['salePricePerKg'] as num?)?.toDouble(),
    );
  }
}

void _validateSalePrice(double? salePrice) {
  if (salePrice != null && (!salePrice.isFinite || salePrice < 0)) {
    throw ArgumentError.value(
      salePrice,
      'salePricePerKg',
      'Must be a finite, non-negative value.',
    );
  }
}

String encodeRecords(List<HarvestRecord> records) =>
    jsonEncode(records.map((record) => record.toJson()).toList());
