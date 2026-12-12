import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wayfern/data/repositories/messages/message_read_repository.dart';
import 'package:wayfern/data/repositories/repository_providers.dart';
import 'package:wayfern/data/services/service_providers.dart';
import 'package:wayfern/domain/models/direct_message.dart';

/// Keeps the read marks in the phone's storage, separately for each account:
///   {"sam@example.com": {"baseline": "...", "partners": {"user-id": "..."}}}
class MessageReadRepositoryLocal extends MessageReadRepository {
  static const _key = 'messageReads';

  String? _email;

  @override
  ReadMarks build() {
    _email = ref.watch(
      authRepositoryProvider.select((auth) => auth.account?.email),
    );
    final email = _email;
    final saved = email == null ? null : _readAll()[email];
    if (saved != null) {
      return ReadMarks(
        baseline: DateTime.parse(saved['baseline'] as String),
        byPartner: {
          for (final entry in (saved['partners'] as Map).entries)
            entry.key as String: DateTime.parse(entry.value as String),
        },
      );
    }
    // First time on this phone: everything already there counts as read, so
    // only messages that arrive from now on show up as unread.
    final marks = ReadMarks(baseline: DateTime.now());
    if (email != null) unawaited(_save(email, marks));
    return marks;
  }

  @override
  Future<void> markRead(String partnerId, DateTime upTo) async {
    final marks = state.reading(partnerId, upTo);
    if (identical(marks, state)) return;
    state = marks;
    final email = _email;
    if (email != null) await _save(email, marks);
  }

  Map<String, dynamic> _readAll() {
    final text = ref.read(localStorageServiceProvider).getString(_key);
    if (text == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(text) as Map);
    } on FormatException {
      return {};
    }
  }

  Future<void> _save(String email, ReadMarks marks) {
    final all = _readAll();
    all[email] = {
      'baseline': marks.baseline.toIso8601String(),
      'partners': {
        for (final entry in marks.byPartner.entries)
          entry.key: entry.value.toIso8601String(),
      },
    };
    return ref
        .read(localStorageServiceProvider)
        .setString(_key, jsonEncode(all));
  }
}
