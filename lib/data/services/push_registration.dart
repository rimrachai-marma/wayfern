import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:wayfern/data/services/push_service.dart';
import 'package:wayfern/data/services/supabase_service.dart';

/// Keeps the server's list of "phones to alert" right for the signed-in user.
class PushRegistration {
  PushRegistration({required this._push, required this._supabase});

  final PushService _push;
  final SupabaseService? _supabase;
  StreamSubscription<String>? _refreshes;

  /// Saves this phone for the signed-in account. Does nothing for guests, in
  /// demo mode, or when alerts are not set up or were refused.
  Future<void> register() async {
    final supabase = _supabase;
    if (supabase == null || supabase.currentUser == null) return;
    final token = await _push.requestToken();
    if (token == null) return;
    await _save(token);
    _refreshes ??= _push.tokenRefreshes.listen(
      (token) => unawaited(_save(token)),
    );
  }

  /// Stops alerts for this account on this phone. Call before signing out,
  /// while the account can still change its own list.
  Future<void> unregister() async {
    final supabase = _supabase;
    if (supabase == null) return;
    try {
      final token = await _push.currentToken();
      if (token != null) await supabase.unregisterDevice(token);
    } on Exception catch (error) {
      debugPrint('Could not stop alerts: $error');
    }
  }

  Future<void> _save(String token) async {
    final supabase = _supabase;
    if (supabase == null || supabase.currentUser == null) return;
    try {
      await supabase.registerDevice(token);
    } on Exception catch (error) {
      // Most likely push.sql has not been run yet. The app works without it.
      debugPrint('Could not save the push token: $error');
    }
  }

  void dispose() => unawaited(_refreshes?.cancel());
}
