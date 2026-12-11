import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/ui/booking/view_models/booking_viewmodel.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  final provider = bookingViewModelProvider(
    sampleDestinations.firstWhere((d) => d.id == 'eiffel'),
  );
  late ProviderContainer container;

  setUp(() {
    container =
        ProviderContainer.test(
            overrides: [
              ...createOverrides(storage: FakeLocalStorageService()),
              clockProvider.overrideWithValue(() => DateTime(2026, 12, 11)),
            ],
          )
          // Keeps the auto-disposed view model alive during the test.
          ..listen(provider, (_, _) {});
  });

  test('starts with a three night stay a week from today', () {
    final state = container.read(provider);

    expect(state.checkIn, DateTime(2026, 12, 18));
    expect(state.nights, 3);
    expect(state.quote.total, closeTo(430.08, 0.001));
  });

  test('rejects a stay shorter than one night', () {
    final day = DateTime(2027);

    expect(container.read(provider.notifier).setDates(day, day), isFalse);
    expect(container.read(provider).nights, 3);
  });

  test('confirm saves the booking', () async {
    await container.read(provider.notifier).confirm();

    expect(
      container.read(bookingRepositoryProvider).single.destinationId,
      'eiffel',
    );
  });
}
