import 'package:wayfern/data/services/local_storage_service.dart';

/// In-memory storage for tests.
class FakeLocalStorageService implements LocalStorageService {
  FakeLocalStorageService([Map<String, Object>? initial])
    : values = {...?initial};

  final Map<String, Object> values;

  @override
  bool? getBool(String key) => values[key] as bool?;

  @override
  String? getString(String key) => values[key] as String?;

  @override
  List<String>? getStringList(String key) => values[key] as List<String>?;

  @override
  Future<void> setBool(String key, {required bool value}) async =>
      values[key] = value;

  @override
  Future<void> setString(String key, String value) async => values[key] = value;

  @override
  Future<void> setStringList(String key, List<String> value) async =>
      values[key] = [...value];

  @override
  Future<void> remove(String key) async => values.remove(key);
}
