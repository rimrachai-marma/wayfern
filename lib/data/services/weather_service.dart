import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:wayfern/domain/models/forecast.dart';

/// Forecasts from Open-Meteo, which needs no API key.
///
/// Free for non-commercial use, with credit. See https://open-meteo.com/en/terms
class WeatherService {
  const WeatherService();

  Future<Forecast> forecast({required double lat, required double lng}) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': lat.toStringAsFixed(2),
      'longitude': lng.toStringAsFixed(2),
      'current': 'temperature_2m,weather_code',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '5',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Forecast failed: ${response.statusCode}',
        uri,
      );
    }
    return parseForecast(jsonDecode(response.body));
  }
}

/// Reads an Open-Meteo reply. Throws [FormatException] if it is not one.
Forecast parseForecast(Object? json) {
  if (json case {
    'current': {
      'temperature_2m': final num temperature,
      'weather_code': final num code,
    },
    'daily': {
      'time': final List<Object?> dates,
      'weather_code': final List<Object?> codes,
      'temperature_2m_max': final List<Object?> highs,
      'temperature_2m_min': final List<Object?> lows,
    },
  }) {
    final days = <DayForecast>[];
    for (var i = 0; i < dates.length; i++) {
      // A day with a missing value is left out.
      if ((dates[i], codes.elementAtOrNull(i)) case (
        final String date,
        final num dayCode,
      )) {
        if ((highs.elementAtOrNull(i), lows.elementAtOrNull(i)) case (
          final num high,
          final num low,
        )) {
          days.add(
            DayForecast(
              date: DateTime.parse(date),
              sky: Sky.fromCode(dayCode.toInt()),
              high: high.round(),
              low: low.round(),
            ),
          );
        }
      }
    }
    return Forecast(
      temperature: temperature.round(),
      sky: Sky.fromCode(code.toInt()),
      days: days,
    );
  }
  throw const FormatException('Not a forecast');
}
