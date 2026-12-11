import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/forecast.dart';
import 'package:wayfern/ui/core/themes/theme_context.dart';
import 'package:wayfern/ui/details/view_models/weather_viewmodel.dart';

class WeatherSection extends ConsumerWidget {
  const WeatherSection(this.destination, {super.key});

  final Destination destination;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider(destination));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.colors.surfaceContainer,
        borderRadius: BorderRadius.circular(18),
      ),
      child: switch (weather) {
        AsyncValue(isLoading: true) => const Center(
          child: CircularProgressIndicator(),
        ),
        AsyncData(:final value) => _ForecastView(value),
        _ => Row(
          children: [
            const Expanded(child: Text("Couldn't load the weather.")),
            TextButton(
              onPressed: () => ref.invalidate(weatherProvider(destination)),
              child: const Text('Try again'),
            ),
          ],
        ),
      },
    );
  }
}

class _ForecastView extends StatelessWidget {
  const _ForecastView(this.forecast);

  final Forecast forecast;

  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(
      color: context.colors.onSurfaceVariant,
      fontSize: 12,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(_icon(forecast.sky), size: 36, color: context.colors.primary),
            const SizedBox(width: 12),
            Text(
              '${forecast.temperature}°C',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text('${forecast.sky.label} now', style: muted)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            for (final (i, day) in forecast.days.indexed)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      i == 0 ? 'Today' : _weekdays[day.date.weekday - 1],
                      style: muted,
                    ),
                    const SizedBox(height: 6),
                    Icon(
                      _icon(day.sky),
                      size: 22,
                      color: context.colors.primary,
                      semanticLabel: day.sky.label,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${day.high}°',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text('${day.low}°', style: muted),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Weather data by Open-Meteo.com', style: muted),
      ],
    );
  }

  static IconData _icon(Sky sky) => switch (sky) {
    Sky.clear => Icons.wb_sunny_outlined,
    Sky.partlyCloudy => Icons.wb_cloudy_outlined,
    Sky.cloudy => Icons.cloud_outlined,
    Sky.fog => Icons.foggy,
    Sky.drizzle => Icons.grain,
    Sky.rain => Icons.water_drop_outlined,
    Sky.snow => Icons.ac_unit,
    Sky.storm => Icons.thunderstorm_outlined,
  };
}
