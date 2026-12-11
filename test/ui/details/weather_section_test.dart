import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/domain/models/forecast.dart';
import 'package:wayfern/ui/details/widgets/weather_section.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_weather_service.dart';

void main() {
  testWidgets('shows an error, then the forecast after trying again', (
    tester,
  ) async {
    final service = FakeWeatherService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          storage: FakeLocalStorageService(),
          weatherService: service,
        ),
        child: MaterialApp(
          home: Scaffold(body: WeatherSection(sampleDestinations.first)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load the weather."), findsOneWidget);

    service.result = Forecast(
      temperature: 28,
      sky: Sky.clear,
      days: [
        DayForecast(
          date: DateTime(2026, 12, 11),
          sky: Sky.rain,
          high: 30,
          low: 23,
        ),
      ],
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('28°C'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('30°'), findsOneWidget);
  });
}
