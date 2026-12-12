import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/ui/lock/widgets/lock_gate.dart';
import 'package:wayfern/ui/settings/widgets/settings_screen.dart';

import '../../../testing/fakes/fake_biometric_service.dart';
import '../../../testing/fakes/fake_local_storage_service.dart';

void main() {
  late FakeLocalStorageService storage;
  late FakeBiometricService biometric;
  var now = DateTime(2026, 12, 12, 9);

  setUp(() {
    now = DateTime(2026, 12, 12, 9);
    biometric = FakeBiometricService();
  });

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    bool lock = false,
  }) async {
    storage = FakeLocalStorageService({if (lock) 'appLock': true});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...createOverrides(storage: storage),
          biometricServiceProvider.overrideWithValue(biometric),
          clockProvider.overrideWithValue(() => now),
        ],
        child: MaterialApp(home: home),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Leaves the app, then comes back after [away].
  Future<void> leaveAndReturn(WidgetTester tester, Duration away) async {
    final binding = tester.binding;
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    now = now.add(away);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
  }

  const gate = LockGate(child: Text('My trips'));

  testWidgets('does nothing when the lock is off', (tester) async {
    await pump(tester, gate);

    expect(find.text('My trips'), findsOneWidget);
    expect(biometric.reasons, isEmpty);
  });

  testWidgets('asks for a fingerprint when the app opens', (tester) async {
    biometric.succeeds = false;
    await pump(tester, gate, lock: true);

    expect(biometric.reasons, ['Unlock Wayfern']);
    expect(find.text('Wayfern is locked'), findsOneWidget);
    expect(find.text('My trips'), findsNothing);

    biometric.succeeds = true;
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('My trips'), findsOneWidget);
    expect(find.text('Wayfern is locked'), findsNothing);
  });

  testWidgets('a short trip away does not lock the app', (tester) async {
    await pump(tester, gate, lock: true);
    expect(find.text('My trips'), findsOneWidget);

    await leaveAndReturn(tester, const Duration(seconds: 10));

    expect(find.text('My trips'), findsOneWidget);
  });

  testWidgets('a long time away locks it again', (tester) async {
    await pump(tester, gate, lock: true);
    biometric.succeeds = false;

    await leaveAndReturn(tester, const Duration(minutes: 5));

    expect(find.text('Wayfern is locked'), findsOneWidget);
    expect(find.text('My trips'), findsNothing);
  });

  group('settings', () {
    testWidgets('turns the lock on after a fingerprint check', (tester) async {
      await pump(tester, const SettingsScreen());

      await tester.tap(find.text('Fingerprint lock'));
      await tester.pumpAndSettle();

      expect(biometric.reasons, ['Confirm it is you to turn on the lock']);
      expect(storage.values['appLock'], isTrue);
    });

    testWidgets('changes nothing if the check fails', (tester) async {
      biometric.succeeds = false;
      await pump(tester, const SettingsScreen());

      await tester.tap(find.text('Fingerprint lock'));
      await tester.pumpAndSettle();

      expect(storage.values['appLock'], isNull);
      expect(find.textContaining('Nothing changed'), findsOneWidget);
    });

    testWidgets('is hidden on a device with no fingerprint', (tester) async {
      biometric.available = false;
      await pump(tester, const SettingsScreen());

      expect(find.text('Fingerprint lock'), findsNothing);
    });
  });
}
