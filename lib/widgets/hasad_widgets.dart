import 'package:material_ui/material_ui.dart';

const hasadGreen = Color(0xFF1F4D36);
const hasadGreenDark = Color(0xFF033621);
const hasadGreenLight = Color(0xFFE8F5E9);
const hasadCanvas = Color(0xFFE9FFED);
const hasadCream = Color(0xFFF4F0E8);
const hasadGold = Color(0xFFD4A338);
const hasadInk = Color(0xFF1A2E22);
const hasadMuted = Color(0xFF536258);
const hasadBorder = Color(0xFFE2DACB);

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.borderColor = hasadBorder,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor),
      boxShadow: const [
        BoxShadow(
          color: Color(0x101F4D36),
          blurRadius: 16,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

class SectionHeading extends StatelessWidget {
  const SectionHeading(
    this.title, {
    super.key,
    this.subtitle,
    this.icon,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (icon != null) ...[
        Icon(icon, color: hasadGreen, size: 22),
        const SizedBox(width: 8),
      ],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: hasadInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(
                subtitle!,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: hasadMuted),
              ),
            ],
          ],
        ),
      ),
    ],
  );
}

class NoticeBox extends StatelessWidget {
  const NoticeBox({
    required this.text,
    super.key,
    this.icon = Icons.info_outline,
    this.color = hasadGreenLight,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: hasadGreen, size: 19),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: hasadInk,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction({
    required this.label,
    required this.onPressed,
    super.key,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 50,
    child: ElevatedButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: hasadGreen,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
  );
}

String formatAmount(double value) => value == value.roundToDouble()
    ? value.toStringAsFixed(0)
    : value.toStringAsFixed(2);

double? parseLocalizedNumber(String input) {
  final normalized = input
      .replaceAllMapped(RegExp('[٠-٩۰-۹]'), (match) {
        final digit = match.group(0)!.runes.single;
        final zero = digit >= 0x06F0 ? 0x06F0 : 0x0660;
        return String.fromCharCode(0x30 + digit - zero);
      })
      .replaceAll('٫', '.')
      .replaceAll('٬', '')
      .replaceAll(',', '.')
      .trim();
  return double.tryParse(normalized);
}

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
