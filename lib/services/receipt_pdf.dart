import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/zakat_models.dart';

class ReceiptPdf {
  static Future<Uint8List> build(HarvestRecord record) async {
    final regular = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf'),
    );
    final bold = pw.Font.ttf(
      await rootBundle.load('assets/fonts/NotoSansArabic-Bold.ttf'),
    );
    final document = pw.Document();
    final theme = pw.ThemeData.withFont(base: regular, bold: bold);

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        build: (context) => [
          pw.Directionality(
            textDirection: pw.TextDirection.rtl,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Text(
                  'حصاد: سجل حساب زكاة الزروع',
                  textAlign: pw.TextAlign.center,
                  style: pw.TextStyle(font: bold, fontSize: 20),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'إيصال معلوماتي، لا يُعد إثباتاً رسمياً للدفع أو الإخراج',
                  textAlign: pw.TextAlign.center,
                  style: const pw.TextStyle(fontSize: 11),
                ),
                pw.Divider(color: PdfColor.fromHex('#D4A338')),
                _row('رقم السجل', record.id, regular, bold),
                _row('المحصول', record.crop, regular, bold),
                _row(
                  'الكمية المسجلة',
                  '${_format(record.amount)} ${record.unit.label}',
                  regular,
                  bold,
                ),
                _row(
                  'المقدار بالكيلوجرام',
                  '${_format(record.calculation.totalKg)} كجم',
                  regular,
                  bold,
                ),
                _row('طريقة السقي', record.irrigation.label, regular, bold),
                _row(
                  'النصاب المستخدم التقديري',
                  '${_format(record.calculation.thresholdKg)} كجم',
                  regular,
                  bold,
                ),
                _row(
                  'النسبة المستخدمة',
                  '${_format(record.calculation.rate * 100)}٪',
                  regular,
                  bold,
                ),
                pw.Container(
                  margin: const pw.EdgeInsets.only(top: 14),
                  padding: const pw.EdgeInsets.all(14),
                  decoration: pw.BoxDecoration(
                    color: PdfColor.fromHex('#E8F5E9'),
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    'المقدار المحسوب: ${_format(record.calculation.dueKg)} كجم',
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(font: bold, fontSize: 17),
                  ),
                ),
                pw.SizedBox(height: 14),
                pw.Text(
                  'الحساب مبني على قيم مرجعية قابلة للتعديل. يُرجى مراجعة جهة علمية موثوقة لتحديد الحكم المناسب لحالتك.',
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return document.save();
  }

  static pw.Widget _row(
    String label,
    String value,
    pw.Font regular,
    pw.Font bold,
  ) => pw.Container(
    padding: const pw.EdgeInsets.symmetric(vertical: 9, horizontal: 5),
    decoration: const pw.BoxDecoration(
      border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300)),
    ),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(value, style: pw.TextStyle(font: bold)),
        pw.Text(label, style: pw.TextStyle(font: regular)),
      ],
    ),
  );

  static String _format(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2);
}
