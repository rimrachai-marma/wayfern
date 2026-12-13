/// The category names an admin chose to show as filter chips, in order.
abstract class CategoryRepository {
  /// Empty when there is no categories table (or it is empty): the app then
  /// uses its built-in list.
  List<String> get names;

  Future<void> load();
}
