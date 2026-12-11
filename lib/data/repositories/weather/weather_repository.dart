import 'package:wayfern/domain/models/destination.dart';
import 'package:wayfern/domain/models/forecast.dart';

abstract class WeatherRepository {
  Future<Forecast> forecast(Destination destination);
}
