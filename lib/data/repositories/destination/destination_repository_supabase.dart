import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/repositories/destination/destination_repository.dart';
import 'package:wayfern/data/services/destination_card.dart';
import 'package:wayfern/data/services/local_storage_service.dart';
import 'package:wayfern/data/services/sample_data.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/destination.dart';

/// The destinations the app has met so far, from the database's
/// `destination_cards` view (which has each place's rating, review count,
/// "from" price, offer and photos worked out already).
///
/// Nothing is downloaded at start: it begins with the copy saved on the
/// device. Pages of search results are added as they arrive ([remember]), a
/// place asked for by id is fetched when it is missing ([findById]), and
/// [loadAll] fetches everything for the few screens that need the whole list.
/// Without internet it shows the saved copy, or the samples if there is none.
class DestinationRepositorySupabase extends DestinationRepository {
  DestinationRepositorySupabase({
    required this._supabase,
    required this._storage,
    this.onChanged,
  });

  static const _copyKey = 'savedDestinationCards';
  static const _wait = Duration(seconds: 8);

  final SupabaseService _supabase;
  final LocalStorageService _storage;

  /// Called after places arrive later on, so screens can draw them.
  final void Function()? onChanged;

  /// The rows as the database sent them, which are also what is saved.
  final _rows = <String, Map<String, dynamic>>{};
  var _byId = <String, Destination>{};
  List<Destination> _destinations = const [];

  /// Wanted by [findById], waiting to be fetched together.
  final _wanted = <String>{};
  final _inFlight = <String>{};

  /// Asked for and not found (or the database could not be reached). Not asked
  /// for again until [loadAll] succeeds, or a screen would ask forever.
  final _missed = <String>{};
  var _scheduled = false;
  Future<void>? _all;

  @override
  List<Destination> get destinations =>
      _destinations.isEmpty ? sampleDestinations : _destinations;

  @override
  Future<void> load() async {
    final copy = _storage.getString(_copyKey);
    if (copy == null) return;
    _add((jsonDecode(copy) as List<dynamic>).cast<Map<String, dynamic>>());
  }

  @override
  Future<void> loadAll() => _all ??= _fetchAll();

  Future<void> _fetchAll() async {
    try {
      final rows = await _supabase.fetchDestinationCards().timeout(_wait);
      if (rows.isNotEmpty) {
        _rows.clear();
        _missed.clear();
        _add(rows);
        await _save();
        onChanged?.call();
        return;
      }
    } on Exception catch (error) {
      debugPrint('Could not load destinations: $error');
    }
    _all = null; // a later screen may try again
  }

  @override
  void remember(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) return;
    _missed.removeAll([for (final row in rows) row['id'] as String]);
    _add(rows);
    unawaited(_save());
  }

  @override
  Future<void> refresh(String id) async {
    try {
      final found = await _supabase.fetchDestinationCard(id).timeout(_wait);
      if (found.isEmpty) return;
      _add(found);
      await _save();
    } on Exception catch (error) {
      debugPrint('Could not refresh $id: $error');
    }
  }

  @override
  bool isResolving(String id) => _wanted.contains(id) || _inFlight.contains(id);

  @override
  Destination? findById(String id) {
    final held = _byId[id];
    if (held != null) return held;
    if (_missed.contains(id)) {
      // Could not be fetched: the samples are better than nothing.
      for (final sample in sampleDestinations) {
        if (sample.id == id) return sample;
      }
      return null;
    }
    if (!isResolving(id)) {
      _wanted.add(id);
      if (!_scheduled) {
        _scheduled = true;
        scheduleMicrotask(_fetchWanted);
      }
    }
    return null;
  }

  Future<void> _fetchWanted() async {
    _scheduled = false;
    final ids = _wanted.toList();
    _wanted.clear();
    if (ids.isEmpty) return;
    _inFlight.addAll(ids);
    try {
      final rows = await _supabase
          .fetchDestinationCardsByIds(ids)
          .timeout(_wait);
      _add(rows);
      final found = {for (final row in rows) row['id']};
      _missed.addAll(ids.where((id) => !found.contains(id)));
      await _save();
    } on Exception catch (error) {
      debugPrint('Could not fetch places: $error');
      _missed.addAll(ids);
    }
    _inFlight.removeAll(ids);
    onChanged?.call();
  }

  /// Adds the rows, replacing any with the same id, in a new list so anything
  /// watching it notices the change.
  void _add(List<Map<String, dynamic>> rows) {
    for (final row in rows) {
      _rows[row['id'] as String] = row;
    }
    _destinations = [for (final row in _rows.values) destinationFromCard(row)];
    _byId = {for (final d in _destinations) d.id: d};
  }

  Future<void> _save() =>
      _storage.setString(_copyKey, jsonEncode(_rows.values.toList()));
}
