import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wayfern/data/repositories/category/category_repository.dart';
import 'package:wayfern/data/repositories/category/category_repository_supabase.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';

import '../../testing/fakes/fake_local_storage_service.dart';
import '../../testing/fakes/fake_supabase_service.dart';

class _Categories extends CategoryRepository {
  _Categories(this.names);

  @override
  final List<String> names;

  @override
  Future<void> load() async {}
}

void main() {
  late FakeSupabaseService supabase;
  late FakeLocalStorageService storage;

  setUp(() {
    supabase = FakeSupabaseService();
    storage = FakeLocalStorageService();
  });

  CategoryRepositorySupabase create() =>
      CategoryRepositorySupabase(supabase: supabase, storage: storage);

  test('loads the names in the order the table gives', () async {
    supabase.categories.addAll([
      {'name': 'Beaches'},
      {'name': 'Safari'},
    ]);
    final repository = create();
    await repository.load();

    expect(repository.names, ['Beaches', 'Safari']);
  });

  test('keeps the saved copy without internet', () async {
    supabase.categories.add({'name': 'Safari'});
    await create().load();

    supabase.offline = true;
    final offline = create();
    await offline.load();

    expect(offline.names, ['Safari']);
  });

  test('an empty table gives an empty list, not an error', () async {
    final repository = create();
    await repository.load();

    expect(repository.names, isEmpty);
  });

  test('the chips start with All, then the table, else the built-in list', () {
    List<String> chips(List<String> table) {
      final container = ProviderContainer(
        overrides: [
          categoryRepositoryProvider.overrideWithValue(_Categories(table)),
        ],
      );
      addTearDown(container.dispose);
      return container.read(categoriesProvider);
    }

    expect(chips(['Safari', 'City']), ['All', 'Safari', 'City']);
    expect(chips([]), [
      'All',
      'Mountains',
      'Islands',
      'Beaches',
      'Historical',
      'City',
      'Cultural',
    ]);
  });
}
