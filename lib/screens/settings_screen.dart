import 'package:material_ui/material_ui.dart';

import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.settings,
    required this.onSave,
    super.key,
  });

  final FarmSettings settings;
  final Future<void> Function(FarmSettings settings) onSave;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _ownerController;
  late final TextEditingController _farmController;
  late final TextEditingController _regionController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _rainRateController;
  late final TextEditingController _machineRateController;
  late final TextEditingController _mixedRateController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final settings = widget.settings;
    _ownerController = TextEditingController(text: settings.ownerName);
    _farmController = TextEditingController(text: settings.farmName);
    _regionController = TextEditingController(text: settings.region);
    _thresholdController = TextEditingController(
      text: formatAmount(settings.rules.thresholdKg),
    );
    _rainRateController = TextEditingController(
      text: formatAmount(settings.rules.rainFedRate * 100),
    );
    _machineRateController = TextEditingController(
      text: formatAmount(settings.rules.machineRate * 100),
    );
    _mixedRateController = TextEditingController(
      text: formatAmount(settings.rules.mixedRate * 100),
    );
  }

  @override
  void dispose() {
    _ownerController.dispose();
    _farmController.dispose();
    _regionController.dispose();
    _thresholdController.dispose();
    _rainRateController.dispose();
    _machineRateController.dispose();
    _mixedRateController.dispose();
    super.dispose();
  }

  double? _readNumber(TextEditingController controller) =>
      parseLocalizedNumber(controller.text);

  Future<void> _save() async {
    final threshold = _readNumber(_thresholdController);
    final rain = _readNumber(_rainRateController);
    final machine = _readNumber(_machineRateController);
    final mixed = _readNumber(_mixedRateController);
    if (threshold == null ||
        !threshold.isFinite ||
        threshold <= 0 ||
        rain == null ||
        !rain.isFinite ||
        rain < 0 ||
        rain > 100 ||
        machine == null ||
        !machine.isFinite ||
        machine < 0 ||
        machine > 100 ||
        mixed == null ||
        !mixed.isFinite ||
        mixed < 0 ||
        mixed > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تحقق من النصاب والنسب؛ يجب أن تكون النسب بين ٠ و١٠٠.'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await widget.onSave(
        widget.settings.copyWith(
          ownerName: _ownerController.text.trim(),
          farmName: _farmController.text.trim(),
          region: _regionController.text.trim(),
          rules: ZakatRules(
            thresholdKg: threshold,
            rainFedRate: rain / 100,
            machineRate: machine / 100,
            mixedRate: mixed / 100,
          ),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حفظ الإعدادات محلياً.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ الإعدادات: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      const SectionHeading(
        'إعدادات الحساب والمزرعة',
        subtitle: 'بيانات اختيارية وقيم مرجعية قابلة للتعديل',
        icon: Icons.manage_accounts_outlined,
      ),
      const SizedBox(height: 14),
      SurfaceCard(
        child: Column(
          children: [
            _SettingField(
              controller: _ownerController,
              label: 'الاسم (اختياري)',
              icon: Icons.person_outline,
            ),
            const SizedBox(height: 10),
            _SettingField(
              controller: _farmController,
              label: 'اسم المزرعة (اختياري)',
              icon: Icons.agriculture_outlined,
            ),
            const SizedBox(height: 10),
            _SettingField(
              controller: _regionController,
              label: 'المنطقة',
              icon: Icons.location_on_outlined,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const SectionHeading(
        'القيم المرجعية للحساب',
        subtitle: 'تُطبّق على الحسابات الجديدة فقط',
        icon: Icons.tune,
      ),
      const SizedBox(height: 8),
      SurfaceCard(
        child: Column(
          children: [
            _SettingField(
              controller: _thresholdController,
              label: 'النصاب المستخدم بالكيلوجرام',
              icon: Icons.scale_outlined,
              numeric: true,
            ),
            const SizedBox(height: 10),
            _SettingField(
              controller: _rainRateController,
              label: 'نسبة السقي الطبيعي (%)',
              icon: Icons.cloud_outlined,
              numeric: true,
              suffix: '%',
            ),
            const SizedBox(height: 10),
            _SettingField(
              controller: _machineRateController,
              label: 'نسبة السقي بآلة (%)',
              icon: Icons.water_outlined,
              numeric: true,
              suffix: '%',
            ),
            const SizedBox(height: 10),
            _SettingField(
              controller: _mixedRateController,
              label: 'نسبة السقي المشترك (%)',
              icon: Icons.tune,
              numeric: true,
              suffix: '%',
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      const NoticeBox(
        text:
            'الإعدادات تُحفظ محلياً. قيم ٦٥٣ كجم و١٠٪ و٥٪ و٧٫٥٪ مأخوذة من التصميم كافتراضات قابلة للتعديل، ولا تمثل فتوى رسمية.',
        icon: Icons.gavel_outlined,
        color: Color(0xFFFFF3D6),
      ),
      const SizedBox(height: 14),
      PrimaryAction(
        label: _saving ? 'جارٍ الحفظ…' : 'حفظ الإعدادات',
        icon: Icons.save_outlined,
        onPressed: _saving ? null : _save,
      ),
    ],
  );
}

class _SettingField extends StatelessWidget {
  const _SettingField({
    required this.controller,
    required this.label,
    required this.icon,
    this.numeric = false,
    this.suffix,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool numeric;
  final String? suffix;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: numeric
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    decoration: InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      suffixText: suffix,
    ),
  );
}
