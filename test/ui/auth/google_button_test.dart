import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/ui/auth/widgets/auth_screen.dart';

import '../../../testing/fakes/fake_local_storage_service.dart';
import '../../../testing/fakes/fake_supabase_service.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    FakeSupabaseService? supabase,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: createOverrides(
          storage: FakeLocalStorageService(),
          supabase: supabase,
        ),
        child: const MaterialApp(home: AuthScreen()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers Google sign-in when connected to Supabase', (
    tester,
  ) async {
    final supabase = FakeSupabaseService();
    await pump(tester, supabase: supabase);

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(supabase.googleOpened, isTrue);
  });

  testWidgets('hides the Google button in demo mode', (tester) async {
    await pump(tester);

    expect(find.text('Continue with Google'), findsNothing);
  });
}
