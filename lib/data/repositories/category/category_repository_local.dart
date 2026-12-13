import 'package:wayfern/data/repositories/category/category_repository.dart';

/// Demo mode has no categories table.
class CategoryRepositoryLocal extends CategoryRepository {
  @override
  List<String> get names => const [];

  @override
  Future<void> load() async {}
}
