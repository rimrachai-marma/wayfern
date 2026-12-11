import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';

class TravelInfo extends StatelessWidget {
  const TravelInfo(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.wb_sunny_outlined, 'Best time', destination.bestTime),
      (Icons.payments_outlined, 'Currency', destination.currency),
      (Icons.translate, 'Language', destination.language),
      (Icons.schedule, 'Time zone', destination.timeZone),
      (Icons.lightbulb_outline, 'Local tip', destination.tip),
    ];
    return Column(
      children: [
        for (final (icon, label, value) in rows)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon, color: context.colors.primary),
            title: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            subtitle: Text(
              value,
              style: TextStyle(fontSize: 15, color: context.colors.onSurface),
            ),
          ),
      ],
    );
  }
}
