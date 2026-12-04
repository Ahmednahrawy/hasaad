import 'package:material_ui/material_ui.dart';

import '../models/zakat_models.dart';
import '../widgets/hasad_widgets.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({
    required this.settings,
    required this.onSettingsChanged,
    super.key,
  });

  final FarmSettings settings;
  final Future<void> Function(FarmSettings settings) onSettingsChanged;

  static const _seasons = [
    _SeasonReminder(
      id: 'dates',
      title: 'موسم جذاذ التمور',
      crops: 'التمور',
      regions: 'تختلف المواقيت باختلاف المنطقة والصنف',
      season: 'تقدير موسمي: أواخر الصيف إلى الخريف',
      icon: Icons.spa_outlined,
    ),
    _SeasonReminder(
      id: 'grains',
      title: 'موسم حصاد الحبوب',
      crops: 'القمح والشعير والحبوب',
      regions: 'تختلف المواقيت بحسب موعد الزراعة والمناخ',
      season: 'راجع تقويم منطقتك الزراعي',
      icon: Icons.grain,
    ),
    _SeasonReminder(
      id: 'olives',
      title: 'موسم جني الزيتون',
      crops: 'الزيتون',
      regions: 'تختلف مواقيت الجني بحسب الصنف والمنطقة',
      season: 'تابع نضج المحصول محلياً',
      icon: Icons.park_outlined,
    ),
  ];

  Future<void> _persist(BuildContext context, FarmSettings updated) async {
    try {
      await onSettingsChanged(updated);
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر حفظ إعداد التذكير: $error')),
      );
    }
  }

  Future<void> _toggleReminder(
    BuildContext context,
    _SeasonReminder season,
    bool enabled,
  ) async {
    final ids = [...settings.enabledReminderIds];
    if (enabled && !ids.contains(season.id)) ids.add(season.id);
    if (!enabled) ids.remove(season.id);
    await _persist(context, settings.copyWith(enabledReminderIds: ids));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      const SectionHeading(
        'تنبيهات مواسم الحصاد والجذاذ',
        subtitle: 'مواعيد إرشادية؛ تحقق من التوقيت المحلي لمحصولك',
        icon: Icons.calendar_month_outlined,
      ),
      const SizedBox(height: 14),
      SurfaceCard(
        color: const Color(0xFFFFF3D6),
        borderColor: const Color(0xFFE9C36F),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.notifications_active_outlined, color: hasadGreen),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'تذكيرات داخل التطبيق',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            const Text(
              'اختر المواسم التي تريد إبقاءها ضمن قائمة المتابعة. هذه النسخة لا ترسل إشعارات إلى نظام الجهاز.',
            ),
            const SizedBox(height: 8),
            Material(
              color: Colors.transparent,
              child: SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('تفعيل قائمة التذكيرات'),
                value: settings.remindersEnabled,
                activeTrackColor: hasadGreen,
                onChanged: (enabled) => _persist(
                  context,
                  settings.copyWith(remindersEnabled: enabled),
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      ..._seasons.map((season) {
        final enabled = settings.enabledReminderIds.contains(season.id);
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: hasadGreenLight,
                      child: Icon(season.icon, color: hasadGreen),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        season.title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Switch.adaptive(
                      value: enabled,
                      activeTrackColor: hasadGreen,
                      onChanged: settings.remindersEnabled
                          ? (value) => _toggleReminder(context, season, value)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('المحاصيل: ${season.crops}'),
                const SizedBox(height: 4),
                Text(
                  season.season,
                  style: const TextStyle(
                    color: hasadGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  season.regions,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: hasadMuted),
                ),
              ],
            ),
          ),
        );
      }),
      const NoticeBox(
        text: 'يكون إخراج الزكاة عند تحقق شروطها ووقت الحصاد؛ لا تعتمد على موعد موسمي عام وحده.',
        icon: Icons.info_outline,
      ),
    ],
  );
}

class _SeasonReminder {
  const _SeasonReminder({
    required this.id,
    required this.title,
    required this.crops,
    required this.regions,
    required this.season,
    required this.icon,
  });

  final String id;
  final String title;
  final String crops;
  final String regions;
  final String season;
  final IconData icon;
}
