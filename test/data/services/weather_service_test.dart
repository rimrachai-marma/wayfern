import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/services/weather_service.dart';
import 'package:wayfern/domain/models/forecast.dart';

void main() {
  test('reads a reply and skips days with missing values', () {
    final forecast = parseForecast({
      'current': {'temperature_2m': 27.6, 'weather_code': 61},
      'daily': {
        'time': ['2026-12-11', '2026-12-12'],
        'weather_code': [0, 95],
        'temperature_2m_max': [30.4, null],
        'temperature_2m_min': [22.5, 21],
      },
    });

    expect(forecast.temperature, 28);
    expect(forecast.sky, Sky.rain);
    expect(forecast.days, hasLength(1));
    expect(forecast.days.single.sky, Sky.clear);
    expect(forecast.days.single.high, 30);
    expect(forecast.days.single.low, 23);
  });

  test('rejects a reply that is not a forecast', () {
    expect(() => parseForecast({'error': true}), throwsFormatException);
  });

  test('groups weather codes', () {
    expect(Sky.fromCode(2), Sky.partlyCloudy);
    expect(Sky.fromCode(3), Sky.cloudy);
    expect(Sky.fromCode(55), Sky.drizzle);
    expect(Sky.fromCode(81), Sky.rain);
    expect(Sky.fromCode(86), Sky.snow);
    expect(Sky.fromCode(99), Sky.storm);
  });
}
