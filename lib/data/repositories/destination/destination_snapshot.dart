import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/domain/models/destination.dart';

/// A look at another repository's destinations. A new one is made whenever the
/// destinations change, so a screen watching the provider is redrawn: the
/// repository underneath keeps its list, but a provider only tells its watchers
/// about a new object.
class DestinationSnapshot extends DestinationRepository {
  DestinationSnapshot(this._inner);

  final DestinationRepository _inner;

  @override
  List<Destination> get destinations => _inner.destinations;

  @override
  Future<void> load() => _inner.load();

  @override
  Future<void> loadAll() => _inner.loadAll();

  @override
  Future<void> refresh(String id) => _inner.refresh(id);

  @override
  void remember(List<Map<String, dynamic>> rows) => _inner.remember(rows);

  @override
  bool isResolving(String id) => _inner.isResolving(id);

  @override
  Destination? findById(String id) => _inner.findById(id);
}
