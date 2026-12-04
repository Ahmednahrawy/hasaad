import 'package:material_ui/material_ui.dart';

import '../widgets/hasad_widgets.dart';

class FiqhGuideScreen extends StatelessWidget {
  const FiqhGuideScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('دليل النصاب والأحكام'),
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: 'النصاب والمكاييل'),
            Tab(text: 'السقي والنسب'),
            Tab(text: 'أسئلة عامة'),
          ],
        ),
      ),
      body: const TabBarView(
        children: [
          _GuidePage(children: [_NisabGuide(), _MeasureGuide()]),
          _GuidePage(children: [_IrrigationGuide(), _ExpenseGuide()]),
          _GuidePage(children: [_GeneralGuide()]),
        ],
      ),
    ),
  );
}

class _GuidePage extends StatelessWidget {
  const _GuidePage({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      ...children.expand(
        (child) => [child, const SizedBox(height: 12)],
      ),
      const NoticeBox(
        text:
            'هذا ملخص تثقيفي عام ولا يُعد فتوى أو استشارة شرعية. تختلف التفاصيل باختلاف المحصول والظروف والمرجع الفقهي؛ استشر جهة علمية موثوقة.',
        icon: Icons.info_outline,
        color: Color(0xFFFFF3D6),
      ),
    ],
  );
}

class _NisabGuide extends StatelessWidget {
  const _NisabGuide();

  @override
  Widget build(BuildContext context) => const SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          'أصل النصاب',
          subtitle: 'حديث نبوي مشهور في نصاب الزروع',
          icon: Icons.menu_book_outlined,
        ),
        SizedBox(height: 12),
        Text(
          '«لَيْسَ فِيمَا دُونَ خَمْسَةِ أَوْسُقٍ صَدَقَةٌ»',
          style: TextStyle(
            color: hasadGreen,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            height: 1.7,
          ),
        ),
        SizedBox(height: 4),
        Text('رواه البخاري ومسلم'),
        Divider(height: 24),
        Text(
          'التحويل من الوسق إلى وزن حديث تقريبي يتأثر بنوع المحصول وكثافته ورطوبته. لذلك يعرض التطبيق قيمة قابلة للتعديل ولا يجعلها معياراً ملزماً.',
          style: TextStyle(height: 1.6),
        ),
      ],
    ),
  );
}

class _MeasureGuide extends StatelessWidget {
  const _MeasureGuide();

  @override
  Widget build(BuildContext context) => const SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          'تحويل المكاييل',
          subtitle: 'أرقام تقريبية للشرح فقط',
          icon: Icons.scale_outlined,
        ),
        SizedBox(height: 12),
        _FactLine(label: 'الوسق الواحد', value: '٦٠ صاعاً'),
        _FactLine(label: 'النصاب المذكور في التصميم', value: '٥ أوسق'),
        _FactLine(label: 'التقدير الوزني المستخدم افتراضياً', value: '٦٥٣ كجم'),
        SizedBox(height: 10),
        Text(
          'تحقق من الوزن الملائم للمحصول بعينه؛ فالحبوب والثمار لا تتساوى في الكثافة.',
          style: TextStyle(color: hasadMuted, height: 1.5),
        ),
      ],
    ),
  );
}

class _IrrigationGuide extends StatelessWidget {
  const _IrrigationGuide();

  @override
  Widget build(BuildContext context) => const SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          'طريقة السقي',
          subtitle: 'النسب التالية مرجعية قابلة للتعديل',
          icon: Icons.water_drop_outlined,
        ),
        SizedBox(height: 12),
        _FactLine(label: 'سقي طبيعي بلا كلفة', value: '١٠٪'),
        _FactLine(label: 'سقي بآلة ومؤونة', value: '٥٪'),
        _FactLine(label: 'سقي مشترك', value: '٧٫٥٪'),
        SizedBox(height: 10),
        Text(
          'تُطبّق هذه القيم في الآلة الحاسبة على سبيل التقدير، ولا تحسم تفاصيل الحالات المختلطة أو اختلاف الاجتهادات.',
          style: TextStyle(color: hasadMuted, height: 1.5),
        ),
      ],
    ),
  );
}

class _ExpenseGuide extends StatelessWidget {
  const _ExpenseGuide();

  @override
  Widget build(BuildContext context) => const SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          'المؤونة والديون',
          subtitle: 'راجع الحكم الخاص بحالتك',
          icon: Icons.receipt_long_outlined,
        ),
        SizedBox(height: 10),
        Text(
          'قد تختلف معالجة تكاليف الإنتاج والديون بين المسائل والآراء الفقهية. لا تخصم الآلة الحاسبة ديوناً أو نفقات تلقائياً؛ اطلب توجيهاً شرعياً موثوقاً قبل اعتماد النتيجة.',
          style: TextStyle(height: 1.6),
        ),
      ],
    ),
  );
}

class _GeneralGuide extends StatelessWidget {
  const _GeneralGuide();

  @override
  Widget build(BuildContext context) => const SurfaceCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          'أسئلة شائعة',
          subtitle: 'إجابات عامة وليست حكماً لحالة بعينها',
          icon: Icons.help_outline,
        ),
        SizedBox(height: 12),
        Text(
          'متى أراجع النصاب؟\nبعد تقدير المحصول الصافي المناسب للقياس، مع مراعاة نوعه ورطوبته.',
          style: TextStyle(height: 1.7),
        ),
        Divider(height: 24),
        Text(
          'هل يلزم مرور الحول؟\nتُذكر زكاة الزروع في سياق الحصاد، لكن تفاصيل التطبيق تعتمد على المحصول والظروف والمرجع الفقهي.',
          style: TextStyle(height: 1.7),
        ),
        Divider(height: 24),
        Text(
          'هل يمكن إخراج القيمة نقداً؟\nتختلف الفتاوى والأنظمة في ذلك؛ اسأل جهة علمية موثوقة في بلدك.',
          style: TextStyle(height: 1.7),
        ),
      ],
    ),
  );
}

class _FactLine extends StatelessWidget {
  const _FactLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          value,
          style: const TextStyle(
            color: hasadGreen,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
