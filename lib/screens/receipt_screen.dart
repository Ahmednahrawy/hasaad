import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../models/zakat_models.dart';
import '../services/receipt_pdf.dart';
import '../widgets/hasad_widgets.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({required this.record, super.key});

  final HarvestRecord record;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  bool _sharing = false;

  Future<void> _sharePdf() async {
    setState(() => _sharing = true);
    try {
      final bytes = await ReceiptPdf.build(widget.record);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'hasad-zakat-${widget.record.id}.pdf',
        subject: 'إيصال معلوماتي لحساب زكاة المحصول',
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('تعذر إنشاء ملف PDF: $error')));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('إيصال حساب الزكاة')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        SurfaceCard(
          color: Colors.white,
          borderColor: hasadGold,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.energy_savings_leaf_outlined,
                color: hasadGreen,
                size: 38,
              ),
              const SizedBox(height: 8),
              Text(
                'حصاد',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: hasadGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Text(
                'إيصال معلوماتي لحساب زكاة الزروع',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              const NoticeBox(
                text:
                    'غير رسمي — لا يثبت الدفع أو الإخراج ولا يحمل اعتماداً أو ختماً رقمياً.',
                icon: Icons.info_outline,
                color: Color(0xFFFFF3D6),
              ),
              const Divider(height: 28),
              _ReceiptLine(label: 'مرجع السجل', value: widget.record.id),
              _ReceiptLine(label: 'المحصول', value: widget.record.crop),
              _ReceiptLine(
                label: 'تاريخ التسجيل',
                value: formatDate(widget.record.harvestedAt),
              ),
              _ReceiptLine(
                label: 'الكمية',
                value:
                    '${formatAmount(widget.record.calculation.totalKg)} كجم',
              ),
              _ReceiptLine(
                label: 'طريقة السقي',
                value: widget.record.irrigation.label,
              ),
              _ReceiptLine(
                label: 'النصاب المرجعي المستخدم',
                value:
                    '${formatAmount(widget.record.calculation.thresholdKg)} كجم',
              ),
              _ReceiptLine(
                label: 'النسبة المرجعية',
                value:
                    '${formatAmount(widget.record.calculation.rate * 100)}٪',
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: hasadGreenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const Text('المقدار المحسوب'),
                    const SizedBox(height: 3),
                    Text(
                      '${formatAmount(widget.record.calculation.dueKg)} كجم',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: hasadGreen,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'القيم المستخدمة تقديرية وقابلة للتعديل. راجع جهة علمية موثوقة لتحديد الحكم المناسب لحالتك.',
                textAlign: TextAlign.center,
                style: TextStyle(color: hasadMuted, height: 1.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PrimaryAction(
          label: _sharing ? 'جارٍ تجهيز PDF…' : 'مشاركة / حفظ PDF',
          icon: Icons.picture_as_pdf_outlined,
          onPressed: _sharing ? null : _sharePdf,
        ),
      ],
    ),
  );
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label, style: const TextStyle(color: hasadMuted))),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
