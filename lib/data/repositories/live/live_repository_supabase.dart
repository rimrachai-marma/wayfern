import 'dart:async';

import 'package:wayfern/data/repositories/live/live_repository.dart';
import 'package:wayfern/data/services/live_channel.dart';
import 'package:wayfern/data/services/supabase_service.dart';
import 'package:wayfern/domain/models/live_state.dart';

class LiveRepositorySupabase implements LiveRepository {
  LiveRepositorySupabase({required this._supabase});

  final SupabaseService _supabase;

  @override
  String get myId => _supabase.currentUser?.id ?? '';

  @override
  LiveRoom join(String topic) => _Room(_supabase, topic, myId);
}

class _Room implements LiveRoom {
  _Room(SupabaseService supabase, String topic, this._myId) {
    _channel = supabase.openLiveChannel(
      topic,
      userId: _myId,
      onOnline: (ids) {
        _online = ids;
        _emit();
      },
      onTyping: _heard,
    );
  }

  /// While someone keeps typing, others are told this often.
  static const _repeatAfter = Duration(seconds: 2);

  /// Someone not heard from for this long has stopped, even if the message
  /// saying so was lost.
  static const _forgetAfter = Duration(seconds: 4);

  final String _myId;
  late final LiveChannel _channel;
  final _states = StreamController<LiveState>.broadcast();
  Set<String> _online = const {};
  final _typing = <String, String>{};
  final _expiry = <String, Timer>{};

  /// Running while the others already know this user is typing.
  Timer? _quiet;
  bool _toldTyping = false;

  @override
  Stream<LiveState> get states => _states.stream;

  @override
  void setOnline(bool online) => _channel.setOnline(online);

  @override
  void setTyping(bool typing, {required String name}) {
    if (typing) {
      if (_quiet?.isActive ?? false) return;
      _quiet = Timer(_repeatAfter, () {});
    } else {
      if (!_toldTyping) return;
      _quiet?.cancel();
    }
    _toldTyping = typing;
    _channel.sendTyping({'id': _myId, 'name': name, 'typing': typing});
  }

  void _heard(Map<String, dynamic> event) {
    final id = event['id'];
    if (id is! String || id == _myId) return;
    _expiry.remove(id)?.cancel();
    if (event['typing'] == true) {
      _typing[id] = event['name'] as String? ?? 'Someone';
      _expiry[id] = Timer(_forgetAfter, () {
        _typing.remove(id);
        _emit();
      });
    } else {
      _typing.remove(id);
    }
    _emit();
  }

  void _emit() {
    if (_states.isClosed) return;
    _states.add(LiveState(online: _online, typing: Map.of(_typing)));
  }

  @override
  Future<void> close() async {
    for (final timer in _expiry.values) {
      timer.cancel();
    }
    _quiet?.cancel();
    await _states.close();
    await _channel.close();
  }
}
