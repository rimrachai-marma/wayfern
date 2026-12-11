import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wayfern/app.dart';
import 'package:wayfern/config/dependencies.dart';
import 'package:wayfern/data/services/connectivity_service.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await SharedPreferencesStorageService.create();
  final supabase = await SupabaseService.tryInitialize();

  runApp(
    ProviderScope(
      overrides: createOverrides(
        storage: storage,
        supabase: supabase,
        connectivityService: const ConnectivityService(),
      ),
      child: const WayfernApp(),
    ),
  );
}
