import 'package:flutter/foundation.dart';

/// Base view model that rebuilds its view when any of its sources change.
abstract class ViewModel extends ChangeNotifier {
  ViewModel([List<Listenable> sources = const []])
    : _sources = Listenable.merge(sources) {
    _sources.addListener(notifyListeners);
  }

  final Listenable _sources;
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sources.removeListener(notifyListeners);
    super.dispose();
  }
}
