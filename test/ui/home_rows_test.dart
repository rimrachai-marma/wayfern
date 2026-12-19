import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/domain/models/user_location.dart';
import 'package:wayfern/ui/home/view_models/home_viewmodel.dart';

import '../../testing/fakes/fake_local_storage_service.dart';

void main() {
  test('each row on Home shows at most 6 places', () async {
    final container = ProviderContainer(
      overrides: createOverrides(storage: FakeLocalStorageService()),
    );
    addTearDown(container.dispose);
    container.listen(homeViewModelProvider, (_, _) {});
    // Paris has many places within reach, more than the 6 a row may show.
    await container
        .read(locationRepositoryProvider.notifier)
        .choose(const UserLocation(lat: 48.85, lng: 2.35, label: 'Paris'));

    await pumpEventQueue();
    final home = container.read(homeViewModelProvider);

    expect(home.nearby, hasLength(6));
    expect(home.recommended.length, lessThanOrEqualTo(6));
    expect(home.favorites.length, lessThanOrEqualTo(6));
  });
}
