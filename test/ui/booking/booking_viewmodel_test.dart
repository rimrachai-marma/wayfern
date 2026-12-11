import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/booking/booking_repository_local.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/ui/booking/view_models/booking_viewmodel.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  late BookingRepositoryLocal repository;
  late BookingViewModel viewModel;

  setUp(() {
    repository = BookingRepositoryLocal(storage: FakeLocalStorageService());
    viewModel = BookingViewModel(
      destination: sampleDestinations.firstWhere((d) => d.id == 'eiffel'),
      bookingRepository: repository,
      now: () => DateTime(2026, 12, 11),
    );
  });

  test('starts with a three night stay a week from today', () {
    expect(viewModel.checkIn, DateTime(2026, 12, 18));
    expect(viewModel.nights, 3);
    expect(viewModel.quote.total, closeTo(430.08, 0.001));
  });

  test('rejects a stay shorter than one night', () {
    final day = DateTime(2027);

    expect(viewModel.setDates(day, day), isFalse);
    expect(viewModel.nights, 3);
  });

  test('confirm saves the booking', () async {
    await viewModel.confirm.execute();

    expect(repository.bookings.single.destinationId, 'eiffel');
  });
}
