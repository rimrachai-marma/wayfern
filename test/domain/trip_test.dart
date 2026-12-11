import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/domain/models/trip.dart';

void main() {
  final trip = Trip(
    id: 't',
    name: 'Test',
    start: DateTime(2026, 12, 30),
    days: const [[], [], []],
  );

  test('counts days across a new year', () {
    expect(trip.end, DateTime(2027));
  });

  test('adds, reorders and removes stops', () {
    final planned = trip
        .addStop(0, 'bali')
        .addStop(0, 'kyoto')
        .addStop(0, 'bali');
    expect(planned.days[0], ['bali', 'kyoto']);
    expect(planned.moveStop(0, 1, -1).days[0], ['kyoto', 'bali']);
    expect(planned.moveStop(0, 0, -1).days[0], ['bali', 'kyoto']);
    expect(planned.removeStop(0, 0).days[0], ['kyoto']);
    expect(planned.stopCount, 2);
    expect(trip.stopCount, 0);
  });

  test('survives saving and loading', () {
    final loaded = Trip.fromJson(trip.addStop(2, 'phuket').toJson());
    expect(loaded.start, trip.start);
    expect(loaded.days, [
      <String>[],
      <String>[],
      ['phuket'],
    ]);
  });
}
