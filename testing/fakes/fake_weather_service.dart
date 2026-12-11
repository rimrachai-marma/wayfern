import 'package:wayfern/data/services/weather_service.dart';
import 'package:wayfern/domain/models/forecast.dart';

/// Returns [result]; null means the request fails.
class FakeWeatherService implements WeatherService {
  FakeWeatherService([this.result]);

  Forecast? result;

  @override
  Future<Forecast> forecast({required double lat, required double lng}) async =>
      result ?? (throw Exception('offline'));
}
