/// A plan of which places to visit on which day.
class Trip {
  const Trip({
    required this.id,
    required this.name,
    required this.start,
    required this.days,
  });

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    name: json['name'] as String,
    start: DateTime.parse(json['start'] as String),
    days: [
      for (final day in json['days'] as List<dynamic>)
        [...(day as List<dynamic>).cast<String>()],
    ],
  );

  static const maxDays = 30;

  /// How many days a trip from [start] to [end] covers, counting both.
  static int lengthOf(DateTime start, DateTime end) =>
      DateTime.utc(
        end.year,
        end.month,
        end.day,
      ).difference(DateTime.utc(start.year, start.month, start.day)).inDays +
      1;

  final String id;
  final String name;
  final DateTime start;

  /// The destination ids for each day, in the order they are visited.
  final List<List<String>> days;

  // Day arithmetic through the constructor is safe across clock changes.
  DateTime dateOfDay(int day) =>
      DateTime(start.year, start.month, start.day + day);

  DateTime get end => dateOfDay(days.length - 1);

  int get stopCount => days.fold(0, (count, day) => count + day.length);

  /// Renames the trip or moves it to new dates. Places stay on the same day
  /// number; those on days that no longer exist move to the last day.
  Trip edit({
    required String name,
    required DateTime start,
    required DateTime end,
  }) {
    final length = lengthOf(start, end).clamp(1, maxDays);
    final updated = [
      for (var i = 0; i < length; i++) [if (i < days.length) ...days[i]],
    ];
    for (final removed in days.skip(length)) {
      for (final place in removed) {
        if (!updated.last.contains(place)) updated.last.add(place);
      }
    }
    return Trip(id: id, name: name, start: start, days: updated);
  }

  /// Does nothing if the place is already on that day.
  Trip addStop(int day, String destinationId) =>
      days[day].contains(destinationId)
      ? this
      : _withDay(day, [...days[day], destinationId]);

  Trip removeStop(int day, int index) =>
      _withDay(day, [...days[day]]..removeAt(index));

  /// Moves a stop earlier (-1) or later (1) in its day.
  Trip moveStop(int day, int index, int by) {
    final target = index + by;
    if (target < 0 || target >= days[day].length) return this;
    final stops = [...days[day]];
    stops.insert(target, stops.removeAt(index));
    return _withDay(day, stops);
  }

  Trip _withDay(int day, List<String> stops) => Trip(
    id: id,
    name: name,
    start: start,
    days: [for (var i = 0; i < days.length; i++) i == day ? stops : days[i]],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'start': start.toIso8601String(),
    'days': days,
  };
}
