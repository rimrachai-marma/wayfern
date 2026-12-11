import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/favorite/favorite_repository_local.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/data/services/supabase_service.dart';

/// Keeps favorites in the user's account. Guests keep them on the device, which
/// is what the parent class does.
///
/// The heart changes at once, then the change is sent to the server. If sending
/// fails, it is sent again at the next change or app start.
class FavoriteRepositorySupabase extends FavoriteRepositoryLocal {
  static const _copyKey = 'accountFavorites';

  /// Email of the logged-in user, or null for a guest.
  String? _owner;

  /// Changes the server does not know yet: true to save, false to remove.
  Map<String, bool> _unsent = {};

  /// Server work runs one piece at a time, in order.
  Future<void> _queue = Future.value();

  SupabaseService get _supabase => ref.read(supabaseServiceProvider)!;

  @override
  Set<String> build() {
    // Runs again whenever someone logs in or out.
    final owner = ref.watch(
      authRepositoryProvider.select((auth) => auth.account?.email),
    );
    _owner = owner;
    _unsent = {};
    if (owner == null) return super.build();
    final ids = _readCopy(owner);
    _enqueue(owner, download: true);
    return ids;
  }

  @override
  Future<void> toggle(String id) async {
    final owner = _owner;
    if (owner == null) return super.toggle(id);
    final save = !state.contains(id);
    _unsent[id] = save;
    state = _apply(state, {id: save});
    await _writeCopy(owner);
    await _enqueue(owner);
  }

  Future<void> _enqueue(String owner, {bool download = false}) =>
      _queue = _queue.then((_) => _sync(owner, download: download));

  Future<void> _sync(String owner, {required bool download}) async {
    // The user may have logged out while this was waiting its turn.
    if (owner != _owner) return;
    try {
      for (final MapEntry(key: id, value: save) in {..._unsent}.entries) {
        await (save ? _supabase.addFavorite(id) : _supabase.removeFavorite(id));
        if (owner != _owner) return;
        // Keep it if the heart was tapped again while this was being sent.
        if (_unsent[id] == save) _unsent.remove(id);
      }
      if (download) {
        final rows = await _supabase.fetchFavorites();
        if (owner != _owner) return;
        // The server's list, plus anything it has not received yet.
        state = _apply({
          for (final row in rows) row['destination_id'] as String,
        }, _unsent);
      }
    } on Exception catch (error) {
      debugPrint('Could not sync favorites: $error');
    }
    if (owner == _owner) await _writeCopy(owner);
  }

  Set<String> _apply(Set<String> ids, Map<String, bool> changes) {
    final result = {...ids};
    for (final MapEntry(key: id, value: save) in changes.entries) {
      save ? result.add(id) : result.remove(id);
    }
    return Set.unmodifiable(result);
  }

  Future<void> _writeCopy(String owner) => ref
      .read(localStorageServiceProvider)
      .setString(
        _copyKey,
        jsonEncode({
          'owner': owner,
          'ids': [...state],
          'unsent': _unsent,
        }),
      );

  Set<String> _readCopy(String owner) {
    final text = ref.read(localStorageServiceProvider).getString(_copyKey);
    if (text == null) return const {};
    final copy = jsonDecode(text) as Map<String, dynamic>;
    // Never show one account's favorites to another.
    if (copy['owner'] != owner) return const {};
    _unsent = {
      ...(copy['unsent'] as Map<String, dynamic>).cast<String, bool>(),
    };
    return Set.unmodifiable((copy['ids'] as List<dynamic>).cast<String>());
  }
}
