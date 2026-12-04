import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hasaad/models/zakat_models.dart';
import 'package:hasaad/services/receipt_pdf.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('builds a PDF receipt from a harvest calculation', () async {
    final record = HarvestRecord.create(
      crop: 'قمح',
      amount: 1000,
      unit: WeightUnit.kilogram,
      irrigation: IrrigationMethod.machine,
      rules: const ZakatRules(),
      harvestedAt: DateTime(2026, 8, 15),
    );

    final bytes = await ReceiptPdf.build(record);

    expect(utf8.decode(bytes.take(5).toList()), startsWith('%PDF-'));
  });
}
