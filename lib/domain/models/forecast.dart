/// The kinds of weather the app tells apart.
enum Sky {
  clear('Clear'),
  partlyCloudy('Partly cloudy'),
  cloudy('Cloudy'),
  fog('Fog'),
  drizzle('Drizzle'),
  rain('Rain'),
  snow('Snow'),
  storm('Thunderstorm');

  const Sky(this.label);

  final String label;

  /// From a WMO weather code, as used by Open-Meteo.
  static Sky fromCode(int code) => switch (code) {
    0 => clear,
    1 || 2 => partlyCloudy,
    45 || 48 => fog,
    >= 51 && <= 57 => drizzle,
    >= 61 && <= 67 || >= 80 && <= 82 => rain,
    >= 71 && <= 77 || 85 || 86 => snow,
    >= 95 => storm,
    _ => cloudy,
  };
}

class DayForecast {
  const DayForecast({
    required this.date,
    required this.sky,
    required this.high,
    required this.low,
  });

  final DateTime date;
  final Sky sky;

  /// Degrees Celsius.
  final int high;
  final int low;
}

class Forecast {
  const Forecast({
    required this.temperature,
    required this.sky,
    required this.days,
  });

  /// Degrees Celsius, right now.
  final int temperature;
  final Sky sky;

  /// Starts with today, in the destination's own time zone.
  final List<DayForecast> days;
}
