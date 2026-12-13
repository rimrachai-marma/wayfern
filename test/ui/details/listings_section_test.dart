import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/sample_listings.dart';
import 'package:wayfern/domain/models/booking.dart';
import 'package:wayfern/domain/models/listing.dart';
import 'package:wayfern/ui/details/widgets/listings_section.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  Future<Booking> bookFirst(WidgetTester tester, ListingKind kind) async {
    // Tall enough for the whole booking sheet.
    tester.view.physicalSize = const Size(500, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final storage = FakeLocalStorageService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(storage: storage),
        child: MaterialApp(
          home: Scaffold(body: ListingsSection('phuket', kind)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm booking'));
    await tester.pumpAndSettle();
    expect(find.textContaining('saved under Bookings'), findsOneWidget);
    final saved = storage.values['bookings']! as List<String>;
    return Booking.fromJson(jsonDecode(saved.single) as Map<String, dynamic>);
  }

  test('every package has one itinerary entry for each day', () {
    final packages = sampleListings.where((l) => l.isPackage);

    expect(packages, hasLength(sampleDestinations.length));
    for (final package in packages) {
      expect(package.itinerary, hasLength(package.days), reason: package.id);
    }
  });

  testWidgets('books a ride for one day, per person', (tester) async {
    final booking = await bookFirst(tester, ListingKind.transport);

    expect(booking.listingName, 'Direct flight to Phuket');
    expect(booking.isActivity, isFalse);
    expect(booking.rooms, 0);
    expect(booking.checkOut, booking.checkIn);
    // Two people at $140, less Phuket's 20% offer.
    expect(booking.total, closeTo(224, 0.001));
  });

  testWidgets('books a package for several days', (tester) async {
    final booking = await bookFirst(tester, ListingKind.package);
    final start = booking.checkIn;

    expect(booking.listingName, 'Phuket Island Escape');
    expect(booking.isActivity, isFalse);
    expect(booking.rooms, 0);
    // Four days, so it ends three days after it starts.
    expect(booking.checkOut, DateTime(start.year, start.month, start.day + 3));
    // Two people at $420, less Phuket's 20% offer.
    expect(booking.total, closeTo(672, 0.001));
  });

  test('every destination has hotels and activities', () {
    for (final destination in sampleDestinations) {
      for (final kind in ListingKind.values) {
        expect(
          sampleListings.where(
            (l) => l.destinationId == destination.id && l.kind == kind,
          ),
          isNotEmpty,
          reason: '${destination.id} ${kind.name}',
        );
      }
    }
  });

  testWidgets('books a hotel with tax on the stay', (tester) async {
    final booking = await bookFirst(tester, ListingKind.hotel);

    expect(booking.listingName, 'Andaman Cove Resort');
    expect(booking.isActivity, isFalse);
    expect(booking.rooms, 1);
    // 3 nights at $120 is $360, less the hotel's 20% offer, plus 12% tax.
    expect(booking.total, closeTo(322.56, 0.001));
  });

  testWidgets('books an activity per person', (tester) async {
    final booking = await bookFirst(tester, ListingKind.activity);

    expect(booking.listingName, 'Island hopping by boat');
    expect(booking.isActivity, isTrue);
    // Two people at $45, less Phuket's 20% offer.
    expect(booking.total, closeTo(72, 0.001));
  });

  test('still reads a booking saved before hotels and activities', () {
    final booking = Booking.fromJson({
      'id': 'WF1',
      'destinationId': 'bali',
      'checkIn': '2026-12-18T00:00:00.000',
      'checkOut': '2026-12-21T00:00:00.000',
      'guests': 2,
      'rooms': 1,
      'total': 100,
      'cancelled': false,
    });

    expect(booking.listingName, isNull);
    expect(booking.isActivity, isFalse);
  });
}
