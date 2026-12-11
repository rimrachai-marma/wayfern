import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/ui/core/ui/offline_banner.dart';

import '../../../testing/fakes/fake_connectivity_service.dart';
import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  testWidgets('appears only while offline', (tester) async {
    final connectivity = FakeConnectivityService();
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          storage: FakeLocalStorageService(),
          connectivityService: connectivity,
        ),
        child: const MaterialApp(home: Scaffold(body: OfflineBanner())),
      ),
    );
    final notice = find.textContaining("You're offline");
    expect(notice, findsNothing);

    connectivity.setOnline(online: false);
    await tester.pumpAndSettle();
    expect(notice, findsOneWidget);

    connectivity.setOnline(online: true);
    await tester.pumpAndSettle();
    expect(notice, findsNothing);
  });
}
