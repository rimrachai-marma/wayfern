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

  test('keeps every place when the trip gets shorter', () {
    final planned = trip
        .addStop(0, 'bali')
        .addStop(1, 'kyoto')
        .addStop(2, 'bali')
        .addStop(2, 'phuket');

    final shorter = planned.edit(
      name: 'Short',
      start: DateTime(2027, 3),
      end: DateTime(2027, 3, 2),
    );

    expect(shorter.id, planned.id);
    expect(shorter.name, 'Short');
    expect(shorter.days, [
      ['bali'],
      ['kyoto', 'bali', 'phuket'],
    ]);
  });

  test('adds empty days when the trip gets longer', () {
    final longer = trip
        .addStop(2, 'bali')
        .edit(name: 'Long', start: trip.start, end: DateTime(2027, 1, 3));

    expect(longer.days, hasLength(5));
    expect(longer.days[2], ['bali']);
    expect(longer.days[4], isEmpty);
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
