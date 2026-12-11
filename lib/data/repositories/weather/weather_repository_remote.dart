import 'package:wayfern/data/repositories/weather/weather_repository.dart';
import 'package:wayfern/data/services/weather_service.dart';
import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/forecast.dart';

class WeatherRepositoryRemote implements WeatherRepository {
  WeatherRepositoryRemote({required this._service});

  final WeatherService _service;

  @override
  Future<Forecast> forecast(Destination destination) =>
      _service.forecast(lat: destination.lat, lng: destination.lng);
}
